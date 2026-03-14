#!/bin/bash
set -e

# Scaffolds a Go DDD Fiber Fx project structure

if [ -z "$1" ]; then
    echo "Usage: $0 <project-directory> [module-name]"
    exit 1
fi

PROJECT_DIR="$1"
MODULE_NAME="${2:-$PROJECT_DIR}"

mkdir -p "$PROJECT_DIR"
cd "$PROJECT_DIR"

echo "Initializing Go module $MODULE_NAME..."
if [ -f "go.mod" ]; then
    echo "go.mod already exists, skipping go mod init."
else
    go mod init "$MODULE_NAME"
fi

echo "Creating directory structure..."
mkdir -p \
    app/acl/adapter \
    app/acl/pl \
    app/acl/port \
    app/domain/example/agg \
    app/domain/example/entity \
    app/domain/example/factory \
    app/domain/example/service \
    app/infra/abstract \
    app/infra/constants \
    app/infra/errors \
    app/ohs/local/appservice \
    app/ohs/pl/example/domain/adapter \
    app/ohs/remote/controller/example \
    build \
    cmd/gorm-gen \
    cmd/server/di \
    configs \
    deployments/charts \
    sql \
    test \
    tools

echo "Generating base boilerplate files..."

# configs/config.yml
cat << 'EOF' > configs/config.yml
appName: "scaffold-app"
httpPort: 8080
env: "dev"
EOF

# configs/config.go
cat << 'EOF' > configs/config.go
package configs

import (
	"os"
	"gopkg.in/yaml.v3"
	"git.pivisys.com/goteam/lazy/config"
)

type Config struct {
	Basic *config.BasicConfiguration `json:",inline" yaml:",inline"`
}

func LoadConfig() (*config.BasicConfiguration, *Config) {
	data, err := os.ReadFile("configs/config.yml")
	if err != nil {
		panic(err)
	}
	var cfg Config
	if err := yaml.Unmarshal(data, &cfg); err != nil {
		panic(err)
	}
	config.SetGlobalConfiguration(cfg.Basic)
	return config.GlobalConfiguration(), &cfg
}
EOF

# app/infra/abstract/dao.go
cat << 'EOF' > app/infra/abstract/dao.go
package abstract

import "gorm.io/gen/field"

type DAO interface {
	GetFields(fields ...string) (result []field.Expr)
}
EOF

# app/ohs/remote/controller/example/example.go
cat << 'EOF' > app/ohs/remote/controller/example/example.go
package example

import "github.com/gofiber/fiber/v3"

type ExampleController struct{}

func NewExampleController() *ExampleController {
	return &ExampleController{}
}

func (c *ExampleController) Check(ctx fiber.Ctx) error {
	return ctx.JSON(fiber.Map{"status": "ok"})
}
EOF

# cmd/server/di/acl.go
cat << 'EOF' > cmd/server/di/acl.go
package di

import "go.uber.org/fx"

var AclModule = fx.Options(
	// Provide ACL components here
)
EOF

# cmd/server/di/domain.go
cat << 'EOF' > cmd/server/di/domain.go
package di

import "go.uber.org/fx"

var DomainModule = fx.Options(
	// Provide Domain services here
)
EOF

# cmd/server/di/infrastructure.go
cat << 'EOF' > cmd/server/di/infrastructure.go
package di

import (
	"YOUR_MODULE_NAME/configs"
	"git.pivisys.com/goteam/lazy/log"
	"go.uber.org/fx"
)

var InfrastructureModule = fx.Options(
	fx.Provide(
		configs.LoadConfig,
		log.ProvideLogger,
	),
)
EOF

# cmd/server/di/routers.go
cat << 'EOF' > cmd/server/di/routers.go
package di

import (
	"YOUR_MODULE_NAME/app/ohs/remote/controller/example"
	"github.com/gofiber/fiber/v3"
	"go.uber.org/fx"
)

var RouterModule = fx.Options(
	fx.Invoke(func(app *fiber.App, exampleCtrl *example.ExampleController) {
		app.Get("/example", exampleCtrl.Check)
	}),
)
EOF

# cmd/server/di/invoke.go
cat << 'EOF' > cmd/server/di/invoke.go
package di

import (
	"context"
	"fmt"
	"github.com/gofiber/fiber/v3"
	"git.pivisys.com/goteam/lazy/config"
	"git.pivisys.com/goteam/lazy/tools/logo"
	"go.uber.org/fx"
	"go.uber.org/zap"
)

var InvokeModule = fx.Options(
	fx.Invoke(func(lifecycle fx.Lifecycle, app *fiber.App, cfg *config.BasicConfiguration, log *zap.Logger) {
		app.Hooks().OnListen(func(_ fiber.ListenData) error {
			logo.NewLogoPrinter(cfg.AppName, logo.WithColor(logo.BlueColor)).Print()
			return nil
		})

		lifecycle.Append(fx.Hook{
			OnStart: func(ctx context.Context) error {
				go func() {
					port := fmt.Sprintf(":%d", cfg.HttpPort)
					if err := app.Listen(port, fiber.ListenConfig{DisableStartupMessage: true}); err != nil {
						log.Error("fiber server failed to start", zap.Error(err))
						panic(err)
					}
				}()
				return nil
			},
			OnStop: func(ctx context.Context) error {
				log.Warn("fiber server stop")
				return app.Shutdown()
			},
		})
	}),
)
EOF

# cmd/server/di/ohs.go
cat << 'EOF' > cmd/server/di/ohs.go
package di

import (
	"YOUR_MODULE_NAME/app/ohs/remote/controller/example"
	"git.pivisys.com/goteam/lazy/config"
	"github.com/gofiber/fiber/v3"
	"go.uber.org/fx"
)

var OhsModule = fx.Options(
	fx.Provide(
		example.NewExampleController,
		func(cfg *config.BasicConfiguration) *fiber.App {
			app := fiber.New(fiber.Config{AppName: cfg.AppName})
			return app
		},
	),
)
EOF

# cmd/server/main.go
cat << 'EOF' > cmd/server/main.go
package main

import (
	"YOUR_MODULE_NAME/cmd/server/di"
	"git.pivisys.com/goteam/lazy/config"
	"git.pivisys.com/goteam/lazy/constants"
	"go.uber.org/fx"
	"go.uber.org/fx/fxevent"
	"go.uber.org/zap"
)

func main() {
	fx.New(
		fx.NopLogger,
		fx.WithLogger(func(log *zap.Logger, cfg *config.BasicConfiguration) fxevent.Logger {
			if cfg.Env == constants.Prod || cfg.Env == constants.Local {
				return fxevent.NopLogger
			}
			return &fxevent.ZapLogger{Logger: log}
		}),
		di.OhsModule,
		di.AclModule,
		di.DomainModule,
		di.InfrastructureModule,
		di.RouterModule,
		di.InvokeModule,
	).Run()
}
EOF

# cmd/gorm-gen/main.go
cat << 'EOF' > cmd/gorm-gen/main.go
package main

import (
	"fmt"

	"github.com/gookit/goutil/strutil"
	"gorm.io/gen"
	"gorm.io/gorm"
)

// Example entity to generate model for, simulating acl layer interfaces
type Example interface{}

func main() {
	// Initialize your gorm.DB connection here
	// db := YOUR_DB_CONNECTION
	// generateModel(db)
	fmt.Println("Please implement your DB connection logic before running gorm-gen")
}

func generateModel(db *gorm.DB) {
	g := gen.NewGenerator(gen.Config{
		OutPath:           "./app/acl/adapter/repository/postgres/repository",
		Mode:              gen.WithDefaultQuery | gen.WithQueryInterface,
		FieldNullable:     true,
		FieldCoverable:    true,
		FieldSignable:     true,
		FieldWithIndexTag: true,
		FieldWithTypeTag:  true,
		WithUnitTest:      false,
	})
	g.UseDB(db)
	g.WithJSONTagNameStrategy(func(columnName string) (tagContent string) {
		return strutil.CamelCase(columnName)
	})
	g.WithTableNameStrategy(func(tableName string) (tableContent string) {
		return fmt.Sprintf("example.%s", tableName)
	})
	
	// Example generation
	// g.ApplyInterface(func(Example) {},
	// 	g.GenerateModel("example_table",
	// 		gen.FieldType("id", "string"),
	// 		gen.FieldType("name", "*string")),
	// )
	
	// Execute generation
	g.Execute()
}
EOF

# Replace YOUR_MODULE_NAME
sed -i "s|YOUR_MODULE_NAME|$MODULE_NAME|g" cmd/server/di/*.go
sed -i "s|YOUR_MODULE_NAME|$MODULE_NAME|g" cmd/server/main.go

# Makefile
cat << 'EOF' > Makefile
.PHONY: build run test tidy

build:
	go build -o bin/server ./cmd/server

run:
	go run ./cmd/server

test:
	go test ./...

tidy:
	go mod tidy
EOF

echo "Pinning stable GORM versions..."
go get gorm.io/gorm@v1.30.0
go get gorm.io/plugin/dbresolver@v1.6.0

echo "Running go mod tidy..."
go mod tidy

echo "Scaffolding complete. You can now run:"
echo "  cd $PROJECT_DIR"
echo "  make run"
