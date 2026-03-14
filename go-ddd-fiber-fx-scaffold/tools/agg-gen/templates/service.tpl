package service

import (
	"context"
	"{{.ModuleName}}/app/acl/adapter/repository/postgres/repository"
	. "{{.ModuleName}}/app/acl/port/repository/{{.BoundedContextLowerCase}}"
	"{{.ModuleName}}/app/domain/{{.BoundedContextLowerCase}}/{{.AggLowerCase}}/entity"
)

type I{{.AggCamelCase}}DomainService interface {
	Create{{.AggCamelCase}}(ctx context.Context, tx *repository.Query, {{.AggLowerCase}} *entity.{{.AggCamelCase}}) (ent *entity.{{.AggCamelCase}}, err error)
	Update{{.AggCamelCase}}(ctx context.Context, tx *repository.Query, {{.AggLowerCase}} *entity.{{.AggCamelCase}}) (err error)
	Delete{{.AggCamelCase}}(ctx context.Context, tx *repository.Query, id string, deleteBy string) (err error)
}

// {{.AggCamelCase}}DomainService TODO 这是最简单的实现，没有考虑任何领域逻辑
type {{.AggCamelCase}}DomainService struct {
	repo {{.AggCamelCase}}Repository
}

func (o {{.AggCamelCase}}DomainService) Create{{.AggCamelCase}}(ctx context.Context, tx *repository.Query, {{.AggLowerCase}} *entity.{{.AggCamelCase}}) (ent *entity.{{.AggCamelCase}}, err error) {
	return o.repo.Create{{.AggCamelCase}}(ctx, tx, {{.AggLowerCase}})
}

func (o {{.AggCamelCase}}DomainService) Update{{.AggCamelCase}}(ctx context.Context, tx *repository.Query, {{.AggLowerCase}} *entity.{{.AggCamelCase}}) (err error) {
	return o.repo.Update{{.AggCamelCase}}(ctx, tx, {{.AggLowerCase}})
}

func (o {{.AggCamelCase}}DomainService) Delete{{.AggCamelCase}}(ctx context.Context, tx *repository.Query, id string, deleteBy string) (err error) {
	return o.repo.Delete{{.AggCamelCase}}(ctx, tx, id, deleteBy)
}

func New{{.AggCamelCase}}DomainService(
    repo {{.AggCamelCase}}Repository,
) I{{.AggCamelCase}}DomainService {
	return {{.AggCamelCase}}DomainService{
	    repo: repo,
	}
}
