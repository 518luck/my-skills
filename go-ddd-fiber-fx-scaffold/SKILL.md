---
name: go-ddd-fiber-fx-scaffold
description: 专门用于从零搭建遵循改良版 Go DDD、Fiber v3 和 Uber Fx 规范的项目目录结构和基础代码的脚手架引擎。当需要“创建一个新的工单系统结构”或“初始化一个新的 Golang 项目框架”时，必须使用此技能。
---

# Go DDD Fiber Fx 项目脚手架引擎

> [!CAUTION]
> **严禁手动创建项目基础文件！**
> 在初始化新项目或模块时，作为 Agent 你**必须**且仅允许通过运行下方定义的 `scaffold.sh` 脚本来生成基础骨架。严禁通过 `write_to_file` 或 `replace_file_content` 手动拼凑目录和代码，这会导致规范偏离和效率低落。

## 什么时候使用此技能？

当用户要求“从头创建一个项目结构”、“搭建一个新的空项目基座并跑通”、“初始化一个遵循 DDD 规范的新模块”时使用。

*(注：如果是要在已有的基座上进行业务功能的迭代开发、完善规范，请使用 `go-ddd-fiber-fx-standard` 技能。)*

---

## 自动初始化工作流

### 1. 执行 Scaffold 脚本

本技能内置了一个强大的 bash 脚本，用于一键完成目录创建、`go mod init`、以及骨架代码（main.go、Fiber 启动、Fx 依赖注入、Config 加载、Health Controller）的生成。

作为 Agent，你**必须**使用 `run_command` 运行以下脚本：

```bash
/home/zjh/.gemini/antigravity/skills/go-ddd-fiber-fx-scaffold/scripts/scaffold.sh <目标目录> <Go模块名>
```

**示例**:
如果用户让你在 `~/Documents/goproject/ticket-backend` 建立名为 `ticket-backend` 的模块：

```bash
/home/zjh/.gemini/antigravity/skills/go-ddd-fiber-fx-scaffold/scripts/scaffold.sh /home/zjh/Documents/goproject/ticket-backend ticket-backend
```

### 2. 生成的目录结构概览

脚本运行完毕后，会生成如下规范的目录结构：

```shell
├── app
│   ├── acl
│   │   ├── adapter
│   │   ├── pl
│   │   └── port
│   ├── domain
│   │   └── example
│   │       ├── agg
│   │       ├── entity
│   │       ├── factory
│   │       └── service
│   ├── infra
│   │   ├── abstract
│   │   │   └── dao.go
│   │   ├── constants
│   │   └── errors
│   └── ohs
│       ├── local
│       │   └── appservice
│       ├── pl
│       │   └── example
│       │       └── domain
│       │           └── adapter
│       └── remote
│           └── controller
│               └── example
│                   └── example.go
├── build
├── cmd
│   ├── gorm-gen
│   │   └── main.go
│   └── server
│       ├── di
│       │   ├── acl.go
│       │   ├── domain.go
│       │   ├── infrastructure.go
│       │   ├── invoke.go
│       │   ├── ohs.go
│       │   └── routers.go
│       └── main.go
├── configs
│   ├── config.go
│   └── config.yml
├── deployments
│   └── charts
├── Makefile
├── sql
├── test
└── tools
    └── agg-gen
```

### 3. 使用 `agg-gen` 工具生成聚合代码

该技能内置了 `agg-gen` 工具，可自动生成典型的聚合代码（包含 OHS、Domain、ACL）。在初始化项目后，若需要创建新的聚合或模块，可以使用以下命令编译并调用该工具：

```bash
# 进入 tools/agg-gen 编译
cd <目标目录>/tools/agg-gen
go mod tidy
go build -o agg-gen .

# 使用工具生成代码
./agg-gen -module=<您的Go模块名> -context=<目标限界上下文> -agg=<首字母小写的聚合名> -subject=<是否为可控制流主体, true或false> -root=<生成到的app目录路径>
```

例如：

```bash
./agg-gen -module=git.pivisys.com/goteam/my-project -context=iot -agg=tunnelcat -subject=true -root=../../app
```

### 4. 使用 `gorm-gen` 规范化 DAO 数据访问层

根据架构规范，你应该始终通过 `gorm-gen` 在 `app/acl/adapter/repository/postgres/repository` 中生成模型与方法操作数据库，而不是手写 SQL 或直接使用 raw GORM。
在 `cmd/gorm-gen/main.go` 中，有一份基本示例，你需要：

1. 配置好正确的 `gorm.DB` 连接。
2. 配置要生成的表策略。
3. 执行 `go run ./cmd/gorm-gen` 以生成 DAO。

在具体的 ACL 层实现中，你应该按以下规范调用生成的 DAO 对象来完成数据操作：
**规范举例：**

```go
// 必须严格在 acl 层里获取通过 gorm-gen 生成的 DAO 层并调用
repository.GetExampleDao(ctx, tx).UpdateXxxField(...)
```

### 5. 验证与启动

脚本生成完毕并且执行了 `go mod tidy` 之后，作为 Agent 你应该进行以下验证工作以确保给用户交付的是“跑通”的基座：

1. `cd <目标目录>`
2. 执行 `make build` 确保没有编译错误。
3. 可选：执行 `make run` （后台运行或测试运行）以确保服务能正确在 8080 端口启动。

## 手动修补或扩展

如果在执行后，用户需要添加额外的第三方依赖（如 `gorm.io/gorm`, `github.com/redis/go-redis/v9` 等），请通过 `go get` 继续安装。

**完成初始化后，你的任务就结束了**。可以提示用户使用 `go-ddd-fiber-fx-standard` 技能进行后续业务迭代。
