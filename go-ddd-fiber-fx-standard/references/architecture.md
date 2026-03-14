# 核心架构规范 (Modified DDD)

> 系统采用严格分层架构。依赖方向：**向内/向下流动**。

---

## 1. `app/ohs` 层 (Open Host Service)

**职责**: 接口定义、协议转换及应用层编排。**禁止包含任何纯业务规则逻辑。**

### 1.1. `remote/controller` (入口控制器)

- **位置**: `app/ohs/remote/controller/{domain}/`
- **框架**: Fiber v3 Handlers
- **执行规则**:
  1. 接收 Fiber 上下文并解析参数到 DTO。
  2. 调用 `pl` 层 Adapter 进行数据转换（如需）。
  3. 调用 Application Service 执行编排。
  4. 组装响应。

### 1.2. `pl` 层 (Published Language / Adapter)

- **位置**: `app/ohs/pl/{domain}/{feature}/adapter`
- **职责**: 充当防腐与翻译角色，将外部 HTTP DTO 转换为内部 Entity 或 Command/Query 对象。以及在框架层进行身份认证解析（如从 context 提取 UserInfo）。

### 1.3. `local/appservice` (Application Service)

- **位置**: `app/ohs/local/appservice/{domain}/`
- **职责**: 事务边界与系统级流程编排。
- **执行规则**:
  - 原则上应尽可能薄，纯业务状态变更应下沉到 Domain Service。
  - 对于涉及多个 Domain Service 的协同，或跨系统分布式事务（如果有 Temporal 或 DTM 等框架接入），由 AppService 统筹编排。
  - 纯本地操作可直接使用 Repository 的 `Transaction` 方法。

---

## 2. `app/domain` 层 (Domain Layer)

**职责**: 纯核心业务逻辑。**必须保持技术中立，不依赖任何第三方基础设施实现（如 Redis、GORM）。**

### 2.1. `entity` (实体)

- **位置**: `app/domain/{domain}/entity/`
- **要求**: 富领域模型，应包含业务验证与行为方法，而不仅仅是贫血的属性集合。

### 2.2. `service` (领域服务)

- **位置**: `app/domain/{domain}/core/service/`
- **执行规则**:
  - 包含无法归属于单一实体的业务规则和流程逻辑。
  - **仅依赖接口（Ports）**，这些接口应定义在 `app/acl/port` 目录下。

---

## 3. `app/acl` 层 (Anti-Corruption Layer)

**职责**: 所有具体基础设施实现的所在地。

### 3.1. `port` (端口接口)

- **位置**: `app/acl/port/{domain}/`
- **内容**: Repository 接口和外部 Client 接口定义。这是由 Domain 层定义的依赖契约。

### 3.2. `adapter` (适配器实现)

- **位置**: `app/acl/adapter/repository/postgres/{domain}/` 等
- **内容**:
  - 实现 `port` 中的契约。
  - 在此处使用 GORM / Gen 调用数据库，或使用 go-redis v9 调用缓存，或实现远程 HTTP 客户端调用外部服务。

---

## 4. 数据库设计规范 (核心铁律)

**所有的底层持久化表设计，必须无条件遵循以下规范。**

### 4.1 必选的系统级字段

在为任何业务创建新表时，除了业务自身所需的字段外，**必须**包含以下 8 个标准系统底座字段。这些字段用于审计、逻辑删除以及底层框架扩展：

```sql
    is_deleted       BOOLEAN                     DEFAULT FALSE,
    create_time      TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(), -- 创建时间
    created_by       UUID,                                      -- 创建人ID
    feature          JSONB,                                     -- 备用扩展字段
    update_time      TIMESTAMP WITHOUT TIME ZONE,
    delete_time      TIMESTAMP WITHOUT TIME ZONE,
    updated_by       UUID,
    deleted_by       UUID
```

> **提示**：如果在生成/编写 GORM Gen 模型映射时，务必记得将这些通用字段映射上，特别是 `feature` 的 `JSON` 映射。

### 4.2 主键规范

- **类型**：所有的表主键（ID）必须是 **`UUID`** 类型（在实体中映射为 `string`，在模型中映射为 `string`）。
- **生成策略**：不依赖数据库自增，由应用层（Domain) 负责在聚合根生成时分配具体的 UUID，然后入库。

### 4.3 零外键约束 (No Foreign Keys)

- **绝对禁止**：在数据库层面**绝对禁止创建任何外键约束（Foreign Key）**。
- **原因**：外键严重影响分库分表、微服务拆分以及海量数据的插入性能。
- **关联保证**：数据之间的一致性和引用完整性由 **Domain 层的业务逻辑** 和 **应用层事务** 来保证。

### 4.4 多租户 (Multi-Tenancy) 设计

在当前体系下，多租户隔离的**标准且唯一**实现方式是通过增加所有的资源归属字段：

- **核心字段**：`owned_by  UUID  NOT NULL`
- **使用规范**：
  - 任何属于某个租户/组织/个人的资源级数据表，都**必须**包含 `owned_by` 字段。
  - **在 OHS 层的 PL 转换器 (Adapter) 中**，从 Fiber Context 里提取当前用户信息。使用 `pl.ExtractorUserInfo(ctx)` 来获取 `Authorization` 结构体：

    ```go
    type Authorization struct {
     Id        string `json:"id"`
     AccountID string `json:"accountID"`
    }
    ```

    这里的 `AccountID` 就是租户 ID，对应数据库中的 `owned_by`，`Id` 则是操作人 ID。获取后需将其放入应用层所需的 Query 或 Command 结构体中。
  - 在每一次数据库查询、更新、逻辑删除的 SQL/Gen 调用中，**强制带上** `WHERE owned_by = ?` 作为横向越权保护的核心隔离栅栏。
