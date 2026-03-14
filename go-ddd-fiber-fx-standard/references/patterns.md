# 开发模式与最佳实践

## 1. Uber Fx 依赖注入规范

以某一个新模块 `User` 为例，标准的层级实现及注册：

```go
// 1. Controller (Fiber Handler)
type UserController struct {
    appService *appservice.UserApplicationService
}
func NewUserController(appService *appservice.UserApplicationService) *UserController {
    return &UserController{appService: appService}
}

// 2. Application Service
type UserApplicationService struct {
    domainService *service.UserDomainService
    userRepo      port.IUserRepository
}
func NewUserApplicationService(ds *service.UserDomainService, repo port.IUserRepository) *UserApplicationService {
    return &UserApplicationService{domainService: ds, userRepo: repo}
}

// 3. Domain Service
func NewUserDomainService() *service.UserDomainService { ... }

// 4. Repository Implementation
func NewUserRepository(db *gorm.DB) port.IUserRepository { ... }
```

### 必须的 DI 注册环节
所有 `NewXXX` 都必须在对应的 `di` 目录下（如 `cmd/server/di/user.go`）使用 `fx.Provide` 声明：

```go
package di

import "go.uber.org/fx"

var UserModule = fx.Options(
    fx.Provide(
        repository.NewUserRepository,
        service.NewUserDomainService,
        appservice.NewUserApplicationService,
        controller.NewUserController,
    ),
    fx.Invoke(
        // 在这里将 Controller 注册到 Fiber Router 中
        func(c *controller.UserController, app *fiber.App) {
            app.Post("/users", c.CreateUser)
        },
    ),
)
```

最后在 `main.go` 的 `fx.New` 中包含 `di.UserModule`。

---

## 2. GORM Gen 分页查询规范

**所有 List 接口通常必须实现分页和条件查询。**

### GORM Gen 接口定义模式：

```go
// cmd/gorm-gen/domain/domain.table.go
type EntityTable interface {
    // FindByParams - 分页条件查询
    //
    // SELECT * FROM @@table
    // WHERE is_deleted=false
    // {{ if name != nil }} AND name ILIKE ('%' || @name || '%') {{end}}
    // ORDER BY create_time DESC
    // {{ if page != nil && limit != nil && *page > 0 && *limit > 0 }}
    //   LIMIT @limit OFFSET ((@page - 1) * @limit)
    // {{ end }}
    FindByParams(name *string, page *int, limit *int) ([]gen.T, error)

    // CountByParams - 条件统计总数
    //
    // SELECT COUNT(*) FROM @@table
    // WHERE is_deleted=false
    // {{ if name != nil }} AND name ILIKE ('%' || @name || '%') {{end}}
    CountByParams(name *string) (int64, error)
}
```

### Application Query 配合

```go
// 基础分页查询结构
type PaginationQuery struct {
    Page  *int
    Limit *int
}

// 具体查询结构
type ListQuery struct {
    PaginationQuery
    Name *string
}
```

Repository 层调用上述 Gen 代码进行分页数据组装，并转换回 Domain Entity 列表，最终由 Controller 封装成响应。

---

## 3. 本地事务包裹模式

对于非分布式事务情况，使用 GORM 或类似机制包裹应用服务的逻辑：

```go
func (o *UserApplicationService) CreateUser(ctx context.Context, cmd CreateUserCommand) error {
    // 开启数据库事务
    return o.userRepo.Transaction(ctx, func(txCtx context.Context) error {
        // 在事务内调用 Domain Service 或直接保存 Entity
        ent := cmd.ToEntity()
        if err := o.domainService.ValidateNewUser(txCtx, ent); err != nil {
            return err
        }
        return o.userRepo.Save(txCtx, ent)
    })
}
```
*注：这里的 `Transaction` 应通过接口定义在 Port 层，具体实现位于 Postgres Adapter 层，隐藏掉 `gorm.DB` 实例，以保证 Domain 不被污染。*