package {{.AggLowerCase}}

import . "{{.ModuleName}}/app/ohs/pl/auth"

type Describe{{.AggCamelCase}}Query struct {
    User Authorization

	ID string
}

type Describe{{.AggCamelCase}}DTO struct {
	ID string `uri:"id" validate:"required,uuid"`
}
