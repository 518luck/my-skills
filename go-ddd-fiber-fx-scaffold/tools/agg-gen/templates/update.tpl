package {{.AggLowerCase}}

import . "{{.ModuleName}}/app/ohs/pl/auth"

type Update{{.AggCamelCase}}Command struct {
    User Authorization

    ID string
	//TODO implement me
}

type Update{{.AggCamelCase}}DTO struct {
    ID string `json:"id" validate:"required,uuid"`
	//TODO implement me
}
