---
name: go-ddd-fiber-fx-standard
description: 专门用于基于 Go 1.25+、Fiber v3、Uber Fx、GORM 及其 Gen 工具、go-redis v9 的改进版 DDD 架构项目的基座搭建与迭代开发引擎。当需要在任意遵循该架构规范的项目中初始化基座、开发功能或排查问题时，必须使用此技能。
---

# Go DDD Fiber Fx 项目规范引擎

> **核心定位**: 此技能为通用 Go 后端项目（采用 Fiber v3 + Fx + GORM 等技术栈）的标准开发工作流规范。Agent 应依据此规范进行项目基座搭建和功能迭代。

## 快速导航

| 参考文档 | 内容 |
|----------|------|
| [architecture.md](references/architecture.md) | 核心架构分层规范（OHS/Domain/ACL） |
| [patterns.md](references/patterns.md) | 常用开发模式与最佳实践（依赖注入、分页、分布式事务等） |
| [example_code.md](references/example_code.md) | **【！极速上手必备，每次进行开发任务时必看！】** DDD 标准垂直切片代码示例，展示如何按我们自己的规范写一个完整的增删改查链路 |
| [checklist.md](references/checklist.md) | 功能交付检查清单与排错指南 |

---

## 1. 项目基座搭建要求

当你需要“创建一个项目基座并搭建跑通”时，需按照以下架构创建目录和基础代码：

### 1.1 技术栈基准

- **Go**: 1.25 以上版本
- **Web框架**: Fiber v3 (`github.com/gofiber/fiber/v3`)，包含 websocket 支持。
- **依赖注入**: Uber Fx (`go.uber.org/fx`)
- **ORM**: GORM (`gorm.io/gorm`) 以及 GORM Gen (`gorm.io/gen`)
- **缓存**: go-redis v9 (`github.com/redis/go-redis/v9`)
- **日志**: Zap (`go.uber.org/zap`)
- **配置**: Yaml v3 (`gopkg.in/yaml.v3`) 结合自定义结构体

### 1.2 核心骨架生成

使用 `run_shell_command` 执行 `go mod init <module_name>`，并创建如下目录：

- `cmd/server/`: 服务主入口 `main.go` 和 `di/` 目录。
- `cmd/gorm-gen/`: GORM 代码生成入口。
- `configs/`: 配置文件和配置加载逻辑。
- `app/`:
  - `ohs/`: (Open Host Service) 接口适配层 (Controller, PL Adapter, AppService)。
  - `domain/`: (Domain) 实体与领域服务。
  - `acl/`: (Anti-Corruption Layer) 仓储/基础设施实现与接口 (Port, Adapter)。
- `sql/`: 存放数据库建表脚本。

跑通项目的标志为：

1. `go build ./cmd/server` 成功
2. 执行 `go run ./cmd/server` 能够启动 Web 服务器并正常响应健康检查接口。

---

## 2. 核心执行规则

### 2.1 依赖方向

**严格向内/向下流动**：`ohs` -> `domain` -> `acl` 接口 -> `acl` 实现。Domain 层是核心，绝不能依赖 `ohs` 或 `acl` 的具体实现。

### 2.2 Uber Fx 依赖注入机制

- **没有自动扫描**，每个 Controller、Service、Repository 只要新增，必须立刻在 `cmd/server/di/` 中的 Provider 列表里注册。
- `main.go` 负责调用 `fx.New(...)` 组装系统。

### 2.3 GORM Gen 工作流（新增表时的完整操作规范）

**⚠️ 极其重要：AI 开发时极易遗漏“生成入口文件的字段映射处理”和“导出包装类的手动创建”，导致 Repository 层无法正常调用。凡是遇到“加入新表”的场景，必须严格执行以下 6 步！**

1️⃣ **准备建表 SQL 并运行建表**：在数据库中执行创建表的 SQL，定义好所有的基础字段、类型、默认值以及描述注释。

2️⃣ **在生成入口文件中添加新表的特殊处理字段（核心易错点）**：
在 `cmd/gorm-gen/main.go` 中（如 `switch tableName` 下）添加该表名，并声明特殊处理的字段类型（如 UUID 转 string，布尔值、时间映射，JSONB 映射等）：

```go
g.ApplyInterface(func(rel entity.Tunnel) {},
 g.GenerateModel("tunnel",
  gen.FieldType("id", "string"),
  gen.FieldType("is_deleted", "bool"),
  gen.FieldType("feature", "datatypes.JSON"),
        // ... 其他映射
 ),
)
```

3️⃣ **准备 gen 前的源 SQL 模板**：
在 `cmd/gorm-gen/{domain}/{domain}.{table}.go` 编写自定义的 SQL 接口（如增删改查方法，返回 `gen.T`）。

4️⃣ **运行生成入口文件**：
执行构建、运行代码生成入口文件（如 `go run cmd/gorm-gen/main.go`），生成相应的 `.gen.go` 动态 SQL 文件。

5️⃣ **创建导出数据库文件（核心易错点）**：
在动态 SQL 文件的同一目录下（`.../postgres/repository/`），**必须新建一个** `export.{表名}.go` 文件（如 `export.iot.tunnel.go`），封装 Dao 结构，以供后续 Repo 层使用。这是一个通用模板：

```go
package repository

import (
 "context"
 "gorm.io/gen/field"
 "gorm.io/gorm"
)

type TunnelDao struct {
 tunnel
}

func NewTunnelDao(db *gorm.DB) *TunnelDao {
 SetDefault(db)
 return &TunnelDao{
  Q.Tunnel,
 }
}

// 注意替换返回的接口类型和调用的结构体
func GetTunnelDao(ctx context.Context, tx *Query) ITunnelDo {
 if tx != nil {
  return tx.Tunnel.WithContext(ctx)
 } else {
  return Q.Tunnel.WithContext(ctx)
 }
}

func (o *TunnelDao) GetFields(fields ...string) (result []field.Expr) {
 for _, v := range fields {
  result = append(result, field.NewField(o.TableName(), v))
 }
 return
}
```

6️⃣ **注入依赖**：最后将建好的数据访问层对象或仓储对象注册到 DI（Fx 依赖注入），确保上层能够顺利调用。

### 2.4 GORM Gen 工作流（仅仅给现有表添加新操作方法时的规范）

当 **表已经存在并且已经在项目中跑通**，现在只是需要 **添加一个新的数据库操作方法**（比如根据特定条件查询、更新某个新字段等）时，流程非常简单，**不需要**重新执行上述的 6 步！只需要以下步骤：

1️⃣ **在 Gen 源 SQL 模板中添加方法签名和 SQL 注释**：
打开 `cmd/gorm-gen/{domain}/{domain}.{table}.go`，找到对应的接口，在其中添加你需要的新方法。

```go
// 例如添加一个根据状态查询列表的方法
// FindByStatus
//
// SELECT * FROM @@table WHERE status=@status AND is_deleted=false
FindByStatus(status string) ([]gen.T, error)
```

2️⃣ **运行生成入口文件**：
执行构建、运行代码生成入口文件（如 `go run cmd/gorm-gen/main.go`）。这会自动更新 `.../postgres/repository/{table}.gen.go` 里的代码以包含你刚刚添加的新方法。

3️⃣ **直接在 Repo 层调用**：
因为 `export.{表名}.go` 已经存在并且依赖已经注入过了，你现在可以直接在对应的 Repository 实现中调用这个新方法了。

**总结**：`export.xxx.go` 和在 `main.go` 中添加特殊字段处理，**只有在第一次建新表时才需要做**。后续给老表加新操作，只需要改 SQL 模板接口 -> 运行 Gen -> 直接使用！

---

## 3. 开发验证（每次提交前必须检查）

⚠️ **警告：仅 `go build` 是不够的。未注册的 DI 服务不会在编译时报错。**

1. 确认所有 `NewXXX` 构造函数是否都在 `di` 目录下被 `fx.Provide` 注册。
2. 运行所有单元测试与集成测试：`go test ./...`
3. 确认接口和代码规范符合 `references/checklist.md`。
