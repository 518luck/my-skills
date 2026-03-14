package {{.AggLowerCase}}

import (
	"context"
	"{{.ModuleName}}/app/acl/adapter/repository/postgres/repository"
	. "{{.ModuleName}}/app/acl/port/repository/{{.BoundedContextLowerCase}}"
	"{{.ModuleName}}/app/domain/{{.BoundedContextLowerCase}}/{{.AggLowerCase}}/entity"
	"github.com/redis/go-redis/v9"
)

type {{.AggCamelCase}}RepositoryImpl struct {
	redis redis.UniversalClient
}

func (o {{.AggCamelCase}}RepositoryImpl) List{{.AggCamelCase}}s(ctx context.Context, tx *repository.Query) (ents []*entity.{{.AggCamelCase}}, err error) {
	//TODO implement me
	panic("implement me")
}

func (o {{.AggCamelCase}}RepositoryImpl) Describe{{.AggCamelCase}}(ctx context.Context, tx *repository.Query, id string) (ent *entity.{{.AggCamelCase}}, err error) {
	//TODO implement me
	panic("implement me")
}

func (o {{.AggCamelCase}}RepositoryImpl) Create{{.AggCamelCase}}(ctx context.Context, tx *repository.Query, {{.AggLowerCase}} *entity.{{.AggCamelCase}}) (ent *entity.{{.AggCamelCase}}, err error) {
	//TODO implement me
	panic("implement me")
}

func (o {{.AggCamelCase}}RepositoryImpl) Update{{.AggCamelCase}}(ctx context.Context, tx *repository.Query, {{.AggLowerCase}} *entity.{{.AggCamelCase}}) (err error) {
	//TODO implement me
	panic("implement me")
}

func (o {{.AggCamelCase}}RepositoryImpl) Delete{{.AggCamelCase}}(ctx context.Context, tx *repository.Query, {{.AggLowerCase}}ID, deletedBy string) (err error) {
	//TODO implement me
	panic("implement me")
}

func New{{.AggCamelCase}}RepositoryImpl(
    redis redis.UniversalClient,
) {{.AggCamelCase}}Repository {
	return {{.AggCamelCase}}RepositoryImpl{
	    redis: redis,
    }
}
