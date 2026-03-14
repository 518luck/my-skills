package adapter

import (
    "context"
    "git.yugeeker.com/goteam/kiosk/domain/auth/repository"
    "git.yugeeker.com/goteam/lazy/tools"
    "git.yugeeker.com/goteam/lazy/tools/ptr"
    "{{.ModuleName}}/app/domain/{{.BoundedContextLowerCase}}/{{.AggLowerCase}}/entity"
    "{{.ModuleName}}/app/ohs/pl"
	. "{{.ModuleName}}/app/ohs/pl/{{.BoundedContextLowerCase}}/{{.AggLowerCase}}"
	"github.com/gofiber/fiber/v3"
)

type I{{.AggCamelCase}}Adapter interface {
	FromList{{.AggCamelCase}}sDTO(ctx fiber.Ctx, dto List{{.AggCamelCase}}sDTO) (query List{{.AggCamelCase}}sQuery, err error)
	FromDescribe{{.AggCamelCase}}DTO(ctx fiber.Ctx, dto Describe{{.AggCamelCase}}DTO) (query Describe{{.AggCamelCase}}Query, err error)
	FromCreate{{.AggCamelCase}}DTO(ctx fiber.Ctx, dto Create{{.AggCamelCase}}DTO) (cmd Create{{.AggCamelCase}}Command, err error)
	FromUpdate{{.AggCamelCase}}DTO(ctx fiber.Ctx, dto Update{{.AggCamelCase}}DTO) (cmd Update{{.AggCamelCase}}Command, err error)
	FromDelete{{.AggCamelCase}}DTO(ctx fiber.Ctx, dto Delete{{.AggCamelCase}}DTO) (cmd Delete{{.AggCamelCase}}Command, err error)

    FromCreate{{.AggCamelCase}}Command(ctx context.Context, cmd Create{{.AggCamelCase}}Command) (ent *entity.{{.AggCamelCase}}, err error)
    FromUpdate{{.AggCamelCase}}Command(ctx context.Context, cmd Update{{.AggCamelCase}}Command) (ent *entity.{{.AggCamelCase}}, err error)

	From{{.AggCamelCase}}Entity(ctx context.Context, ent *entity.{{.AggCamelCase}}) (bo {{.AggCamelCase}}BO, err error)
    From{{.AggCamelCase}}Entities(ctx context.Context, entities []*entity.{{.AggCamelCase}}) (bo {{.AggCamelCase}}sBO, err error)
}

type {{.AggCamelCase}}Adapter struct {
    authRepo repository.AuthRepository
}

func (o {{.AggCamelCase}}Adapter) FromList{{.AggCamelCase}}sDTO(ctx fiber.Ctx, dto List{{.AggCamelCase}}sDTO) (query List{{.AggCamelCase}}sQuery, err error) {
	u, err := pl.ExtractorUserInfo(ctx)
    if err != nil {
        return
    }
    query, err = tools.ConvertObject[List{{.AggCamelCase}}sDTO, List{{.AggCamelCase}}sQuery](&dto)
    if err != nil {
        return
    }
    query.User = u
    return
}

func (o {{.AggCamelCase}}Adapter) FromDescribe{{.AggCamelCase}}DTO(ctx fiber.Ctx, dto Describe{{.AggCamelCase}}DTO) (query Describe{{.AggCamelCase}}Query, err error) {
    u, err := pl.ExtractorUserInfo(ctx)
    if err != nil {
        return
    }
    query, err = tools.ConvertObject[Describe{{.AggCamelCase}}DTO, Describe{{.AggCamelCase}}Query](&dto)
    if err != nil {
        return
    }
    query.User = u
    return
}

func (o {{.AggCamelCase}}Adapter) FromCreate{{.AggCamelCase}}DTO(ctx fiber.Ctx, dto Create{{.AggCamelCase}}DTO) (cmd Create{{.AggCamelCase}}Command, err error) {
    u, err := pl.ExtractorUserInfo(ctx)
    if err != nil {
        return
    }
    cmd, err = tools.ConvertObject[Create{{.AggCamelCase}}DTO, Create{{.AggCamelCase}}Command](&dto)
    if err != nil {
        return
    }
    cmd.User = u
    return
}

func (o {{.AggCamelCase}}Adapter) FromUpdate{{.AggCamelCase}}DTO(ctx fiber.Ctx, dto Update{{.AggCamelCase}}DTO) (cmd Update{{.AggCamelCase}}Command, err error) {
    u, err := pl.ExtractorUserInfo(ctx)
    if err != nil {
        return
    }
    cmd, err = tools.ConvertObject[Update{{.AggCamelCase}}DTO, Update{{.AggCamelCase}}Command](&dto)
    if err != nil {
        return
    }
    cmd.User = u
    return
}

func (o {{.AggCamelCase}}Adapter) FromDelete{{.AggCamelCase}}DTO(ctx fiber.Ctx, dto Delete{{.AggCamelCase}}DTO) (cmd Delete{{.AggCamelCase}}Command, err error) {
    u, err := pl.ExtractorUserInfo(ctx)
    if err != nil {
        return
    }
    cmd, err = tools.ConvertObject[Delete{{.AggCamelCase}}DTO, Delete{{.AggCamelCase}}Command](&dto)
    if err != nil {
        return
    }
    cmd.User = u
    return
}

func (o {{.AggCamelCase}}Adapter) FromCreate{{.AggCamelCase}}Command(ctx context.Context, cmd Create{{.AggCamelCase}}Command) (ent *entity.{{.AggCamelCase}}, err error) {
	ent, err = tools.ConvertObjectPtr[Create{{.AggCamelCase}}Command, entity.{{.AggCamelCase}}](&cmd)
	if err != nil {
		return
	}
	ent.OperatedBy = cmd.User.ID
	ent.CreatedBy = cmd.User.ID
	return
}

func (o {{.AggCamelCase}}Adapter) FromUpdate{{.AggCamelCase}}Command(ctx context.Context, cmd Update{{.AggCamelCase}}Command) (ent *entity.{{.AggCamelCase}}, err error) {
	ent, err = tools.ConvertObjectPtr[Update{{.AggCamelCase}}Command, entity.{{.AggCamelCase}}](&cmd)
	if err != nil {
		return
	}
	ent.UpdatedBy = ptr.String(cmd.User.ID)
	ent.OperatedBy = cmd.User.ID
	return
}

func (o {{.AggCamelCase}}Adapter) From{{.AggCamelCase}}Entity(ctx context.Context, ent *entity.{{.AggCamelCase}}) (bo {{.AggCamelCase}}BO, err error) {
	bo, err = tools.ConvertObject[entity.{{.AggCamelCase}}, {{.AggCamelCase}}BO](ent)
	if err != nil {
		return
	}
	bo.CreateBy = o.authRepo.GetOperatorInfo(ctx, ptr.String(ent.CreatedBy))
	return
}

func (o {{.AggCamelCase}}Adapter) From{{.AggCamelCase}}Entities(ctx context.Context, entities []*entity.{{.AggCamelCase}}) (bo {{.AggCamelCase}}sBO, err error) {
	for _, ent := range entities {
		boItem, err := o.From{{.AggCamelCase}}Entity(ctx, ent)
		if err != nil {
			return nil, err
		}
		bo = append(bo, boItem)
	}
	return bo, nil
}

func New{{.AggCamelCase}}Adapter(authRepo repository.AuthRepository) I{{.AggCamelCase}}Adapter {
	return {{.AggCamelCase}}Adapter{authRepo: authRepo}
}
