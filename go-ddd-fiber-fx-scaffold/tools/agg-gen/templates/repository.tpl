package {{.BoundedContextLowerCase}}

import (
	"context"
	"{{.ModuleName}}/app/acl/adapter/repository/postgres/repository"
	"{{.ModuleName}}/app/domain/{{.BoundedContextLowerCase}}/{{.AggLowerCase}}/entity"
)

type {{.AggCamelCase}}Repository interface {
	List{{.AggCamelCase}}s(ctx context.Context, tx *repository.Query) (ents []*entity.{{.AggCamelCase}}, err error)
	Describe{{.AggCamelCase}}(ctx context.Context, tx *repository.Query, id string) (ent *entity.{{.AggCamelCase}}, err error)
	Create{{.AggCamelCase}}(ctx context.Context, tx *repository.Query, {{.AggLowerCase}} *entity.{{.AggCamelCase}}) (ent *entity.{{.AggCamelCase}}, err error)
	Update{{.AggCamelCase}}(ctx context.Context, tx *repository.Query, {{.AggLowerCase}} *entity.{{.AggCamelCase}}) (err error)
	Delete{{.AggCamelCase}}(ctx context.Context, tx *repository.Query, {{.AggLowerCase}}Id, deletedBy string) (err error)
}
