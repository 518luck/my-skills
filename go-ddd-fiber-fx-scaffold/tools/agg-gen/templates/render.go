package templates

import (
	"bytes"
	_ "embed"
	"github.com/pascaldekloe/name"
	"strings"
	"text/template"
)

type DomainConfig struct {
	ModuleName              string // 用于填充模板文件
	BoundedContextLowerCase string // 用于填充模板文件，也用于拼接文件目录
	AggCamelCase            string // 用于填充模板文件
	AggLowerCase            string // 用于拼接文件目录
	AggUpperCase            string // 用于拼接文件目录（这个字段只被entity.tpl用到）
	CanBeSubject            bool   // 用于填充模板文件（这个字段只被entity.tpl用到）
}

func NewAggConfig(moduleName, packageName, aggName string, canBeSubject bool) *DomainConfig {
	return &DomainConfig{
		ModuleName:              moduleName,
		BoundedContextLowerCase: strings.ToLower(packageName),
		AggCamelCase:            name.CamelCase(aggName, true),
		AggLowerCase:            strings.ToLower(aggName),
		AggUpperCase:            strings.ToUpper(aggName),
		CanBeSubject:            canBeSubject,
	}
}

//go:embed update.tpl
var UpdateDTO string

//go:embed create.tpl
var CreateDTO string

//go:embed delete.tpl
var DeleteDTO string

//go:embed list.tpl
var ListDTO string

//go:embed describe.tpl
var DescribeDTO string

//go:embed ohs-adapter.tpl
var OHSAdapter string

//go:embed applicationservice.tpl
var ApplicationService string

//go:embed controller.tpl
var Controller string

//go:embed route.tpl
var Route string

//go:embed entity.tpl
var Entity string

//go:embed service.tpl
var Service string

//go:embed repository-impl.tpl
var RepositoryImpl string

//go:embed repository.tpl
var Repository string

func RenderTemplate(config *DomainConfig, tpl string) string {
	// 当模板是独立的、没有嵌套或文件加载需求时，模板实例名称可以随意传，所以这里传""
	t := template.Must(template.New("").Parse(tpl))
	var buf bytes.Buffer
	err := t.Execute(&buf, config)
	if err != nil {
		panic(err)
	}
	return buf.String()
}
