package {{.AggLowerCase}}

import . "{{.ModuleName}}/app/ohs/pl/auth"

type List{{.AggCamelCase}}sQuery struct {
    User Authorization
}

type List{{.AggCamelCase}}sDTO struct {
}
