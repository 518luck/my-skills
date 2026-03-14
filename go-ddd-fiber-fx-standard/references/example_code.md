# DDD 标准垂直切片代码示例

> **背景**：文字描述太过抽象，AI 在开发新功能时必须参考真实的底层代码结构。本文件提供了一个名为 `Task` 的标准 CRUD 垂直切片代码示例，严格遵循 `iot-backend` 演进出的极速标准开发规范，展示了从 OHS -> PL -> AppService -> Domain -> ACL 的依赖注入、参数传递、防腐转换以及事务闭包的完整处理链路。
>
> **在没有旧代码参考的空项目中，请严格照抄此代码结构！**（以下示例假定当前开发项目为 `git.pivisys.com/goteam/scaffold-app`）

---

## 1. OHS 层 (Open Host Service) - 开放主机层

### 1.1 DTO 与 Command 定义 (`app/ohs/pl/example/task/create-task.go`)

DTO 和应用层 Command 放在具体的业务目录下，**不要**和 Adapter 混写。

```go
package task

import (
 "git.pivisys.com/goteam/scaffold-app/app/ohs/pl/auth"
)

// CreateTaskCommand 是下发给应用层的命令对象
type CreateTaskCommand struct {
 User  auth.Authorization // 核心：拦截器解析的多租户信息
 Title string
}

// CreateTaskDTO 是接收前端 HTTP 请求的对象
type CreateTaskDTO struct {
 Title string `json:"title" validate:"required"`
}
```

### 1.2 PL 层数据转换与提取 (`app/ohs/pl/example/task/adapter/task.go`)

防腐层 Adapter：用于将 DTO 转换为 Command/Query 对象，同时在链路入口处提取 Fiber Ctx 中的租户鉴权信息。

```go
package adapter

import (
 "git.pivisys.com/goteam/lazy/tools"
 "github.com/gofiber/fiber/v3"
 "git.pivisys.com/goteam/scaffold-app/app/ohs/pl"
 "git.pivisys.com/goteam/scaffold-app/app/ohs/pl/example/task"
)

type ITaskAdapter interface {
 FromCreateTaskDTO(ctx fiber.Ctx, dto task.CreateTaskDTO) (cmd task.CreateTaskCommand, err error)
}

type TaskAdapter struct{}

func NewTaskAdapter() ITaskAdapter {
 return TaskAdapter{}
}

func (a TaskAdapter) FromCreateTaskDTO(ctx fiber.Ctx, dto task.CreateTaskDTO) (cmd task.CreateTaskCommand, err error) {
 // 【核心规范】：在这里通过 Fiber Ctx 提取 Authorization（包含 AccountID/UserID）
 u, err := pl.ExtractorUserInfo(ctx)
 if err != nil {
  return task.CreateTaskCommand{}, err
 }
 
 // 利用泛型工具转换基本字段
 cmd, err = tools.ConvertObject[task.CreateTaskDTO, task.CreateTaskCommand](&dto)
 if err != nil {
  return task.CreateTaskCommand{}, err
 }
 
 // 将鉴权信息注入 Command，向下传递给应用层以支撑多租户隔离
 cmd.User = u
 return
}
```

### 1.3 Controller 路由层 (`app/ohs/remote/controller/example/task.go`)

```go
package example

import (
 "github.com/gofiber/fiber/v3"
 taskpl "git.pivisys.com/goteam/scaffold-app/app/ohs/pl/example/task"
 "git.pivisys.com/goteam/scaffold-app/app/ohs/pl/example/task/adapter"
 "git.pivisys.com/goteam/scaffold-app/app/ohs/local/appservice/example"
)

type TaskController struct {
 appService *example.TaskApplicationService
 adapter    adapter.ITaskAdapter
}

func NewTaskController(appService *example.TaskApplicationService, adapter adapter.ITaskAdapter) TaskController {
 return TaskController{
  appService: appService,
  adapter:    adapter,
 }
}

func (c TaskController) CreateTask(ctx fiber.Ctx) error {
 var dto taskpl.CreateTaskDTO
 if err := ctx.Bind().Body(&dto); err != nil {
  return err
 }
 
 // 1. PL 层防腐转换并提取 UserInfo
 cmd, err := c.adapter.FromCreateTaskDTO(ctx, dto)
 if err != nil {
  return err
 }
 
 // 2. 调用应用服务
 res, err := c.appService.CreateTask(ctx.Context(), cmd)
 if err != nil {
  return err
 }
 
 return ctx.JSON(res)
}
```

### 1.4 Route 挂载函数 (`app/ohs/remote/routers/example/task.go`)

【核心规范】：

- 路由挂载逻辑不应直接写在 DI 配置中，而应通过挂载函数传入 Controller 进行挂载。
- 增删改查使用不同的 HTTP 方法：增使用 `POST`，删使用 `DELETE`，改一般使用 `PATCH`，查一般使用 `GET`。
- 【极其重要】：无论是否需要鉴权，在挂载路由时都**绝不允许**手动拼写 `/api` 前缀。所有的路由路径皆以 `/v1` 开头。
  - **需要鉴权的接口**：使用参数 `app fiber.Router` 进行挂载。该 Router 实例在底层 DI 阶段已经被配置到了 `/api` 组（Group）下并应用了鉴权中间件，因此挂载 `/v1/...` 后，实际暴露的 URL 自动为 `/api/v1/...`。
  - **不需要鉴权的公开接口**：使用参数 `public *fiber.App` 进行挂载。该 App 实例位于根级别无鉴权拦截，挂载 `/v1/...` 后，实际暴露的 URL 就是 `/v1/...`。

```go
package example

import (
 "git.pivisys.com/goteam/scaffold-app/app/ohs/remote/controller/example"
 "github.com/gofiber/fiber/v3"
)

func MountTaskRouteGroup(app fiber.Router, public *fiber.App, c example.TaskController) {
 // --- 需要鉴权的接口 (使用 app fiber.Router 挂载，底层自动附带 /api 前缀及鉴权中间件) ---
 app.Post("/v1/tasks", c.CreateTask).Name("CreateTask")
 app.Delete("/v1/tasks/:id", c.DeleteTask).Name("DeleteTask")
 app.Patch("/v1/tasks/:id", c.UpdateTask).Name("UpdateTask")
 app.Get("/v1/tasks/:id", c.GetTask).Name("GetTask")
 app.Get("/v1/tasks", c.ListTasks).Name("ListTasks")

 // --- 不需要鉴权的公开接口 (直接使用 public *fiber.App 挂载到根路径下，最终路径就是 /v1/...) ---
 public.Get("/v1/tasks/public-info", c.GetPublicTaskInfo).Name("GetPublicTaskInfo")
}
```

### 1.5 AppService 应用服务层 (`app/ohs/local/appservice/example/task.go`)

应用层：调度领域对象与持久化操作，管理本地事务或协调跨域服务。

```go
package example

import (
 "context"
 "git.pivisys.com/goteam/scaffold-app/app/domain/example/entity"
 "git.pivisys.com/goteam/scaffold-app/app/domain/example/core/service"
 "git.pivisys.com/goteam/scaffold-app/app/acl/port/repository/example"
 taskpl "git.pivisys.com/goteam/scaffold-app/app/ohs/pl/example/task"
)

type TaskApplicationService struct {
 taskRepo      example.TaskRepository
 domainService *service.TaskDomainService
}

func NewTaskApplicationService(repo example.TaskRepository, ds *service.TaskDomainService) *TaskApplicationService {
 return &TaskApplicationService{
  taskRepo:      repo,
  domainService: ds,
 }
}

func (s *TaskApplicationService) CreateTask(ctx context.Context, cmd taskpl.CreateTaskCommand) (*entity.TaskAggregation, error) {
 var createdTask *entity.TaskAggregation
 
 // 【核心规范】本地事务闭包（Transaction）包裹
 err := s.taskRepo.Transaction(ctx, func(txCtx context.Context) error {
  // 生成聚合根对象
  ent := entity.NewTaskAggregation(cmd.Title, cmd.User)
  
  // 校验业务规则
  if err := s.domainService.CheckTaskRules(txCtx, ent); err != nil {
   return err
  }
  
  // 仓储持久化
  if err := s.taskRepo.CreateTask(txCtx, nil, ent); err != nil {
   return err
  }
  
  createdTask = ent
  return nil
 })
 
 return createdTask, err
}
```

---

## 2. Domain 层 (核心业务逻辑)

### 2.1 Entity 实体 (`app/domain/example/entity/task.go`)

```go
package entity

import (
 "github.com/google/uuid"
 "time"
 "git.pivisys.com/goteam/scaffold-app/app/ohs/pl/auth"
)

type TaskAggregation struct {
 ID        string
 Title     string
 OwnedBy   string // 租户隔离字段
 CreatedBy string 
 CreatedAt time.Time
}

// NewTaskAggregation 聚合根工厂方法
func NewTaskAggregation(title string, user auth.Authorization) *TaskAggregation {
 return &TaskAggregation{
  ID:        uuid.New().String(),
  Title:     title,
  OwnedBy:   user.AccountID,
  CreatedBy: user.Id,
  CreatedAt: time.Now(),
 }
}
```

### 2.2 Domain Service 领域服务 (`app/domain/example/core/service/task.go`)

```go
package service

import (
 "context"
 "git.pivisys.com/goteam/scaffold-app/app/domain/example/entity"
)

type TaskDomainService struct{}

func NewTaskDomainService() *TaskDomainService {
 return &TaskDomainService{}
}

func (s *TaskDomainService) CheckTaskRules(ctx context.Context, task *entity.TaskAggregation) error {
 return nil
}
```

---

## 3. ACL 层 (基础设施支持层)

### 3.1 Port 接口定义 (`app/acl/port/repository/example/task.go`)

Port 是对基础设施的抽象接口。

```go
package example

import (
 "context"
 "git.pivisys.com/goteam/scaffold-app/app/domain/example/entity"
 "git.pivisys.com/goteam/scaffold-app/app/acl/adapter/repository/postgres/repository"
)

type TaskRepository interface {
 Transaction(ctx context.Context, fn func(txCtx context.Context) error) error
 CreateTask(ctx context.Context, tx *repository.Query, task *entity.TaskAggregation) error
}
```

### 3.2 ACL 层防腐 Adapter (`app/acl/pl/example/task.go`)

【核心规范】：ACL 同样需要防腐器，它的职责是将底层的 Gorm Model 结构翻译回由 Domain 层所主导的 Entity！

```go
package example

import (
 "git.pivisys.com/goteam/lazy/tools"
 "git.pivisys.com/goteam/scaffold-app/app/acl/adapter/repository/postgres/model"
 "git.pivisys.com/goteam/scaffold-app/app/domain/example/entity"
)

type ITaskAclAdapter interface {
 FromModelToTaskAggregation(from model.Task) (to *entity.TaskAggregation, err error)
}

type TaskAclAdapter struct{}

func NewTaskAclAdapter() ITaskAclAdapter {
 return TaskAclAdapter{}
}

func (o TaskAclAdapter) FromModelToTaskAggregation(from model.Task) (to *entity.TaskAggregation, err error) {
 to, err = tools.ConvertObjectPtr[model.Task, entity.TaskAggregation](&from)
 return to, err
}
```

### 3.3 Postgres Repository 实现 (`app/acl/adapter/repository/postgres/example/task.go`)

调用底层 Gen 代码的地方，需要注入并使用 acl_adapter。

```go
package example

import (
 "context"
 port "git.pivisys.com/goteam/scaffold-app/app/acl/port/repository/example"
 "git.pivisys.com/goteam/scaffold-app/app/domain/example/entity"
 "git.pivisys.com/goteam/scaffold-app/app/acl/adapter/repository/postgres/repository"
 aclpl "git.pivisys.com/goteam/scaffold-app/app/acl/pl/example"
 "gorm.io/gorm"
)

type TaskRepositoryImpl struct {
 db             *gorm.DB
 taskAclAdapter aclpl.ITaskAclAdapter
}

func NewTaskRepositoryImpl(db *gorm.DB, adapter aclpl.ITaskAclAdapter) port.TaskRepository {
 return TaskRepositoryImpl{
  db:             db,
  taskAclAdapter: adapter,
 }
}

func (r TaskRepositoryImpl) Transaction(ctx context.Context, fn func(txCtx context.Context) error) error {
 return r.db.WithContext(ctx).Transaction(fn)
}

func (r TaskRepositoryImpl) CreateTask(ctx context.Context, tx *repository.Query, task *entity.TaskAggregation) error {
 // (省略从 entity -> dto/model 的相互处理，具体使用根据项目实际调用的 dao 方法传参而定)
 // 例：return repository.GetTaskDao(ctx, tx).CreateAndReturn(task)
 return nil
}
```

---

## 4. DI 依赖注入层

### 4.1 OHS 与 ACL 注册 (`cmd/server/di/ohs.go`, `cmd/server/di/acl.go`)

把对应的 New 函数按模块分别写入不同的 DI Provide 文件组件中，例如在 `acl.go` 或专用模块下注册 Repository 和 ACL Adapter：

```go
var TaskModule = fx.Options(
 fx.Provide(
  // ACL
  aclpl.NewTaskAclAdapter,
  postgres.NewTaskRepositoryImpl,

  // Domain
  service.NewTaskDomainService,

  // OHS AppService & OHS Adapter
  adapter.NewTaskAdapter,
  appservice.NewTaskApplicationService,
  
  // OHS Controller
  controller.NewTaskController,
 ),
)
```

### 4.2 Router Invoke 挂载 (`cmd/server/di/routers.go`)

注册 `Invoke` 并调用在 `remote/routers/example/task.go` 里预先写好的 Mount 函数将路由关联：

```go
package di

import (
 "go.uber.org/fx"
 router "git.pivisys.com/goteam/scaffold-app/app/ohs/remote/routers/example"
)

func ProvideRouters() fx.Option {
 return fx.Invoke(
  // 将其填入由 fx.Invoke 打包的统一路由列表里
  router.MountTaskRouteGroup,
  // ...其他路由组
 )
}
```
