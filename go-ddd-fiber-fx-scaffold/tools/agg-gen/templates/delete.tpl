package {{.AggLowerCase}}

import . "{{.ModuleName}}/app/ohs/pl/auth"

type Delete{{.AggCamelCase}}Command struct {
    User Authorization

	Id string
}

type Delete{{.AggCamelCase}}DTO struct {
	Id string `uri:"id" validate:"required,uuid"`
}
