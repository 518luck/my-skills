package {{.AggLowerCase}}

import (
	"context"
	"{{.ModuleName}}/app/acl/adapter/repository/postgres/repository"
    "{{.ModuleName}}/app/acl/port/repository/{{.BoundedContextLowerCase}}"
    "{{.ModuleName}}/app/domain/{{.BoundedContextLowerCase}}/{{.AggLowerCase}}/service"
	. "{{.ModuleName}}/app/ohs/pl/{{.BoundedContextLowerCase}}/{{.AggLowerCase}}"
    "{{.ModuleName}}/app/ohs/pl/{{.BoundedContextLowerCase}}/{{.AggLowerCase}}/adapter"
)

type I{{.AggCamelCase}}ApplicationService interface {
	List{{.AggCamelCase}}s(ctx context.Context, query List{{.AggCamelCase}}sQuery) (bo {{.AggCamelCase}}sBO, err error)
	Describe{{.AggCamelCase}}(ctx context.Context, query Describe{{.AggCamelCase}}Query) (bo {{.AggCamelCase}}BO, err error)
	Create{{.AggCamelCase}}(ctx context.Context, cmd Create{{.AggCamelCase}}Command) (bo {{.AggCamelCase}}BO, err error)
	Update{{.AggCamelCase}}(ctx context.Context, cmd Update{{.AggCamelCase}}Command) (err error)
	Delete{{.AggCamelCase}}(ctx context.Context, cmd Delete{{.AggCamelCase}}Command) (err error)
}

// {{.AggCamelCase}}ApplicationService TODO 这是最简单的实现，增删改查没有考虑任何关联资源，查询也没有任何参数
type {{.AggCamelCase}}ApplicationService struct {
    service service.I{{.AggCamelCase}}DomainService
    repo    {{.BoundedContextLowerCase}}.{{.AggCamelCase}}Repository
    adapter adapter.I{{.AggCamelCase}}Adapter
}

func (o {{.AggCamelCase}}ApplicationService) List{{.AggCamelCase}}s(ctx context.Context, query List{{.AggCamelCase}}sQuery) (bo {{.AggCamelCase}}sBO, err error) {
    {{.AggLowerCase}}s, err := o.repo.List{{.AggCamelCase}}s(ctx, nil)
    if err != nil {
        return
    }
    return o.adapter.From{{.AggCamelCase}}Entities(ctx, {{.AggLowerCase}}s)
}

func (o {{.AggCamelCase}}ApplicationService) Describe{{.AggCamelCase}}(ctx context.Context, query Describe{{.AggCamelCase}}Query) (bo {{.AggCamelCase}}BO, err error) {
	ent, err := o.repo.Describe{{.AggCamelCase}}(ctx, nil, query.ID)
	if err != nil {
		return
	}
	return o.adapter.From{{.AggCamelCase}}Entity(ctx, ent)
}

func (o {{.AggCamelCase}}ApplicationService) Create{{.AggCamelCase}}(ctx context.Context, cmd Create{{.AggCamelCase}}Command) (bo {{.AggCamelCase}}BO, err error) {
    ent, err := o.adapter.FromCreate{{.AggCamelCase}}Command(ctx, cmd)
    if err != nil {
        return
    }
    err = repository.Q.Transaction(
        func(tx *repository.Query) (err2 error) {
            ent, err2 = o.service.Create{{.AggCamelCase}}(ctx, tx, ent)
            return err2
        },
    )
    if err != nil {
        return
    }
    return o.adapter.From{{.AggCamelCase}}Entity(ctx, ent)
}

func (o {{.AggCamelCase}}ApplicationService) Update{{.AggCamelCase}}(ctx context.Context, cmd Update{{.AggCamelCase}}Command) (err error) {
    ent, err := o.adapter.FromUpdate{{.AggCamelCase}}Command(ctx, cmd)
	if err != nil {
		return
	}
	return repository.Q.Transaction(
		func(tx *repository.Query) error {
			return o.service.Update{{.AggCamelCase}}(ctx, tx, ent)
		},
	)
}

func (o {{.AggCamelCase}}ApplicationService) Delete{{.AggCamelCase}}(ctx context.Context, cmd Delete{{.AggCamelCase}}Command) (err error) {
	return repository.Q.Transaction(
		func(tx *repository.Query) error {
			return o.service.Delete{{.AggCamelCase}}(ctx, tx, cmd.ID, cmd.User.ID)
		},
	)
}

func New{{.AggCamelCase}}ApplicationService(
    service service.I{{.AggCamelCase}}DomainService,
    repo    {{.BoundedContextLowerCase}}.{{.AggCamelCase}}Repository,
    adapter adapter.I{{.AggCamelCase}}Adapter,
) I{{.AggCamelCase}}ApplicationService {
	return {{.AggCamelCase}}ApplicationService{
	    service: service,
        repo:    repo,
        adapter: adapter,
	}
}
