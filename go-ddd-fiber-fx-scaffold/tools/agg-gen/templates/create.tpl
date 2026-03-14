package {{.AggLowerCase}}

import (
	"git.yugeeker.com/goteam/kiosk/domain/auth/repository"
	. "{{.ModuleName}}/app/ohs/pl/auth"
	"time"
)

type Create{{.AggCamelCase}}Command struct {
    User Authorization

	//TODO implement me
}

type Create{{.AggCamelCase}}DTO struct {
	//TODO implement me
}

type {{.AggCamelCase}}sBO []{{.AggCamelCase}}BO

type {{.AggCamelCase}}BO struct {
    ID string `json:"id"`
    CreateTime  time.Time           `json:"createTime"`
    CreateBy    *string `json:"createBy"`
	//TODO implement me
}