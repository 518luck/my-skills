# 开发检查清单与常见错误

## 1. 完整开发检查清单

### 基础组件链路
- [ ] **SQL/ORM**: 数据表结构是否已创建？`cmd/gorm-gen/` 注解是否编写完毕并生成了代码？
- [ ] **Port Interface**: Domain 层所需的仓储/外部接口是否已在 `app/acl/port/` 定义？
- [ ] **Repository Impl**: `app/acl/adapter/repository/` 中是否完整实现了 Port 的方法？
- [ ] **Domain Entity**: 实体的属性与行为是否在 `app/domain/{domain}/entity/` 中准确表达？
- [ ] **Domain Service**: 业务验证与核心逻辑是否剥离在 `app/domain/{domain}/core/service/`？
- [ ] **Application Service**: 是否在 `app/ohs/local/appservice/` 中正确编排并处理了事务边界？
- [ ] **PL Adapter**: DTO 与 Entity 的双向转换逻辑是否妥善存放在 `app/ohs/pl/` 层？
- [ ] **Controller (Fiber)**: 路由注入、参数解析及响应格式是否标准无误？

### 致命的依赖注入问题
> **⚠️ 关键警告**: Golang 的 `go build` 可以发现语法错误，**但绝对无法发现未注册的 DI 遗漏！**未注册将导致运行时立即 Panic。

- [ ] **Fx Provide 检查**:
  - 新增的 Controller 是否已经在 `di` 中注册？
  - 新增的 Application Service、Domain Service 是否均被 `fx.Provide` 包含？
  - 新增的 Repository 是否已提供？
  - Controller 的路由注入是否在 `fx.Invoke` 中添加完毕？

### 测试环节
- [ ] **单元测试**: 核心 Domain 逻辑是否有表驱动测试覆盖？
- [ ] **集成环境**: 本地或 Docker-compose 的 PostgreSQL/Redis 环境是否启动，服务能否 `go run ./cmd/server` 正常运行而不 Panic？

---

## 2. 常见问题排障指南

### 2.1. 运行时 Panic: "fx: missing dependency"
**症状**: 启动时 `go run` 立即崩溃，提示某个对象类型缺少 Provide。
**原因**: 新增了构造函数 `NewXXX` 但忘记在 `di/{module}.go` 中调用 `fx.Provide` 注册。
**解决**: 前往 `di/` 目录中定位对应模块，添加注册代码。

### 2.2. GORM Gen 无法编译找不到方法
**症状**: 在 Repo 中调用 `genQuery.FindByParams(...)` 报错说无此方法。
**原因**: 修改或添加了 SQL 注解定义，但忘记执行代码生成脚本。
**解决**: 立即执行 `go run cmd/gorm-gen/main.go` 生成新代码。

### 2.3. Fiber "Cannot bind payload" 或请求参数获取失败
**症状**: Postman 测试发送 JSON，但是 Controller 解析到的 DTO 全为空值。
**原因**: Fiber 中结构体 tag 不正确，未匹配请求。Fiber v3 建议使用 `json:"xxx"` 及 `form:"xxx"`，或者是没有正确调用 `c.Bind().Body(dto)` (注意 Fiber 版本变动带来的 API 变化)。

### 2.4. 循环导入 (import cycle not allowed)
**症状**: `go build` 直接抛出依赖死锁错误。
**原因**: 层级关系混乱，例如 Domain 层的实体不小心导入了 Controller 或 Repository 的具体实现。
**解决**: 严格执行“向内依赖”的原则，Domain 层只能依赖 Go 标准库或通用 utils 包，绝不能依赖含有基础设施引用的外层包。所有外部依赖必须通过 `port` 接口依赖注入进来。