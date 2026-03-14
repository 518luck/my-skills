package {{.BoundedContextLowerCase}}

import (
	"{{.ModuleName}}/app/ohs/remote/controller/{{.BoundedContextLowerCase}}/{{.AggLowerCase}}"
	"github.com/gofiber/fiber/v3"
)

func Mount{{.AggCamelCase}}RouteGroup(app fiber.Router, c {{.AggLowerCase}}.{{.AggCamelCase}}Controller) {
	app.Get("/v1/{{.AggLowerCase}}s", c.List{{.AggCamelCase}}s).Name("List{{.AggCamelCase}}s")
	app.Get("/v1/{{.AggLowerCase}}/:id", c.Describe{{.AggCamelCase}}).Name("Describe{{.AggCamelCase}}")
	app.Post("/v1/{{.AggLowerCase}}", c.Create{{.AggCamelCase}}).Name("Create{{.AggCamelCase}}")
	app.Patch("/v1/{{.AggLowerCase}}", c.Update{{.AggCamelCase}}).Name("Update{{.AggCamelCase}}")
	app.Delete("/v1/{{.AggLowerCase}}/:id", c.Delete{{.AggCamelCase}}).Name("Delete{{.AggCamelCase}}")
}
