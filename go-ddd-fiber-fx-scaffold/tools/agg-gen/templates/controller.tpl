package {{.AggLowerCase}}

import (
	resp "git.yugeeker.com/goteam/lazy/app/entities"
	"{{.ModuleName}}/app/ohs/local/appservice/{{.BoundedContextLowerCase}}/{{.AggLowerCase}}"
	. "{{.ModuleName}}/app/ohs/pl/{{.BoundedContextLowerCase}}/{{.AggLowerCase}}"
	"{{.ModuleName}}/app/ohs/pl/{{.BoundedContextLowerCase}}/{{.AggLowerCase}}/adapter"
	"github.com/gofiber/fiber/v3"
	"go.uber.org/zap"
)

type {{.AggCamelCase}}Controller struct {
	log     *zap.Logger
	adapter adapter.I{{.AggCamelCase}}Adapter
	service {{.AggLowerCase}}.I{{.AggCamelCase}}ApplicationService
}

func (o {{.AggCamelCase}}Controller) List{{.AggCamelCase}}s(c fiber.Ctx) (err error) {
	var dto List{{.AggCamelCase}}sDTO
	err = c.Bind().Query(&dto)
	if err != nil {
		return c.JSON(resp.ResponseFromError(err))
	}
	query, err := o.adapter.FromList{{.AggCamelCase}}sDTO(c, dto)
	if err != nil {
		return c.JSON(resp.ResponseFromError(err))
	}
	bo, err := o.service.List{{.AggCamelCase}}s(c.Context(), query)
	if err != nil {
		return c.JSON(resp.ResponseFromError(err))
	}
	return c.JSON(resp.ResponseOK(bo))
}

func (o {{.AggCamelCase}}Controller) Describe{{.AggCamelCase}}(c fiber.Ctx) (err error) {
	var dto Describe{{.AggCamelCase}}DTO
	err = c.Bind().URI(&dto)
	if err != nil {
		return c.JSON(resp.ResponseFromError(err))
	}
	query, err := o.adapter.FromDescribe{{.AggCamelCase}}DTO(c, dto)
	if err != nil {
		return c.JSON(resp.ResponseFromError(err))
	}
	bo, err := o.service.Describe{{.AggCamelCase}}(c.Context(), query)
	if err != nil {
		return c.JSON(resp.ResponseFromError(err))
	}
	return c.JSON(resp.ResponseOK(bo))
}

func (o {{.AggCamelCase}}Controller) Create{{.AggCamelCase}}(c fiber.Ctx) (err error) {
	var dto Create{{.AggCamelCase}}DTO
	err = c.Bind().JSON(&dto)
	if err != nil {
		return c.JSON(resp.ResponseFromError(err))
	}
	cmd, err := o.adapter.FromCreate{{.AggCamelCase}}DTO(c, dto)
	if err != nil {
		return c.JSON(resp.ResponseFromError(err))
	}
	bo, err := o.service.Create{{.AggCamelCase}}(c.Context(), cmd)
	if err != nil {
		return c.JSON(resp.ResponseFromError(err))
	}
	return c.JSON(resp.ResponseOK(bo))
}

func (o {{.AggCamelCase}}Controller) Update{{.AggCamelCase}}(c fiber.Ctx) (err error) {
	var dto Update{{.AggCamelCase}}DTO
	err = c.Bind().JSON(&dto)
	if err != nil {
		return c.JSON(resp.ResponseFromError(err))
	}
	cmd, err := o.adapter.FromUpdate{{.AggCamelCase}}DTO(c, dto)
	if err != nil {
		return c.JSON(resp.ResponseFromError(err))
	}
	err = o.service.Update{{.AggCamelCase}}(c.Context(), cmd)
	return c.JSON(resp.ResponseFromError(err))
}

func (o {{.AggCamelCase}}Controller) Delete{{.AggCamelCase}}(c fiber.Ctx) (err error) {
	var dto Delete{{.AggCamelCase}}DTO
	err = c.Bind().URI(&dto)
	if err != nil {
		return c.JSON(resp.ResponseFromError(err))
	}
	cmd, err := o.adapter.FromDelete{{.AggCamelCase}}DTO(c, dto)
	if err != nil {
		return c.JSON(resp.ResponseFromError(err))
	}
	err = o.service.Delete{{.AggCamelCase}}(c.Context(), cmd)
	return c.JSON(resp.ResponseFromError(err))
}

func New{{.AggCamelCase}}Controller(log *zap.Logger, adapter adapter.I{{.AggCamelCase}}Adapter, service {{.AggLowerCase}}.I{{.AggCamelCase}}ApplicationService) {{.AggCamelCase}}Controller {
	return {{.AggCamelCase}}Controller{adapter: adapter, log: log, service: service}
}
