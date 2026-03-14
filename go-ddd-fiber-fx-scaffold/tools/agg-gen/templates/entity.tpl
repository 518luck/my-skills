package entity

import (
	"fmt"
	"git.yugeeker.com/goteam/lazy/database/types"
	. "{{.ModuleName}}/app/domain/resource/entity"
	"{{.ModuleName}}/app/domain/resource/entity/enum"
	"gorm.io/datatypes"
)

type {{.AggCamelCase}} struct {
	types.BasicInfo
	types.AuditInfo
	Feature  datatypes.JSON `json:"feature,omitempty"`
	OperatedBy string         `json:"-"`

	// TODO implement me
}

// Ctrl+I -> Choose Type: {{.AggCamelCase}} -> Choose Interface to Implement: IResource

func (o *{{.AggCamelCase}}) CanBeCategory() bool {
	//TODO implement me
    panic("implement me")
}

func (o *{{.AggCamelCase}}) HasVersion() bool {
	//TODO implement me
    panic("implement me")
}

func (o *{{.AggCamelCase}}) GetResourceNotationString() string {
	return fmt.Sprintf("%s:metadata:%s:%s", RN_PREFIX, enum.ResourceTypes.{{.AggUpperCase}}, o.ID)
}

func (o *{{.AggCamelCase}}) GetResourceType() enum.ResourceType {
	return enum.ResourceTypes.{{.AggUpperCase}}
}

func (o *{{.AggCamelCase}}) Decode(s OptionalStringSlice) (err error) {
	//TODO implement me
	panic("implement me")
}

func (o *{{.AggCamelCase}}) GetBasicInfo() types.BasicInfo {
	return o.BasicInfo
}

func (o *{{.AggCamelCase}}) GetAuditInfo() types.AuditInfo {
	return o.AuditInfo
}

func (o *{{.AggCamelCase}}) GetOperatedBy() string {
	return o.OperatedBy
}

func (o *{{.AggCamelCase}}) GetFeature() datatypes.JSON {
	return o.Feature
}

func (o *{{.AggCamelCase}}) SetBasicInfo(basicInfo types.BasicInfo) {
	o.BasicInfo = basicInfo
}

func (o *{{.AggCamelCase}}) SetAuditInfo(auditInfo types.AuditInfo) {
	o.AuditInfo = auditInfo
}

func (o *{{.AggCamelCase}}) SetOperator(operatedBy string) {
	o.OperatedBy = operatedBy
}

func (o *{{.AggCamelCase}}) SetFeature(feature datatypes.JSON) {
	o.Feature = feature
}
