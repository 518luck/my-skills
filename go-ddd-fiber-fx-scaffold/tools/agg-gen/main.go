package main

import (
	"flag"
	"fmt"
	"os"
	"path/filepath"

	"agg-gen/templates"
)

func main() {
	var err error
	var moduleName, boundedContextName, aggName, rootPath string
	var canBeSubject bool

	flag.StringVar(&moduleName, "module", "", "Module name (e.g. github.com/my/project)")
	flag.StringVar(&boundedContextName, "context", "", "Bounded context name (e.g. iot)")
	flag.StringVar(&aggName, "agg", "", "Aggregate name (e.g. tunnelcat)")
	flag.BoolVar(&canBeSubject, "subject", false, "Can be subject")
	flag.StringVar(&rootPath, "root", "./app", "Root path for generation (e.g. ./app)")
	flag.Parse()

	if moduleName == "" || boundedContextName == "" || aggName == "" {
		fmt.Println("Usage: agg-gen -module=<module> -context=<context> -agg=<agg> [-subject=true] [-root=./app]")
		os.Exit(1)
	}

	cfg := templates.NewAggConfig(moduleName, boundedContextName, aggName, canBeSubject)
	err = generateOpenHostService(cfg, rootPath)
	if err != nil {
		panic(err)
	}
	err = generateDomainLayer(cfg, rootPath)
	if err != nil {
		panic(err)
	}
	err = generateAntiCorruptionLayer(cfg, rootPath)
	if err != nil {
		panic(err)
	}
}

func generateOpenHostService(cfg *templates.DomainConfig, rootPath string) (err error) {
	defaultFileName := fmt.Sprintf("%s.go", cfg.AggLowerCase)
	appserviceDir := filepath.Join(rootPath, "ohs/local/appservice", cfg.BoundedContextLowerCase, cfg.AggLowerCase)
	ohsPlDir := filepath.Join(rootPath, "ohs/pl", cfg.BoundedContextLowerCase, cfg.AggLowerCase)
	ohsPlAdapterDir := filepath.Join(rootPath, "ohs/pl", cfg.BoundedContextLowerCase, cfg.AggLowerCase, "adapter")
	controllerDir := filepath.Join(rootPath, "ohs/remote/controller", cfg.BoundedContextLowerCase, cfg.AggLowerCase)
	routersDir := filepath.Join(rootPath, "ohs/remote/routers", cfg.BoundedContextLowerCase)

	if err = mkdir(appserviceDir); err != nil {
		return err
	}
	if err = mkdir(ohsPlAdapterDir); err != nil {
		return err
	}
	if err = mkdir(controllerDir); err != nil {
		return err
	}
	if err = mkdir(routersDir); err != nil {
		return err
	}

	if err = writeFile(
		filepath.Join(ohsPlDir, fmt.Sprintf("create-%s.go", cfg.AggLowerCase)),
		[]byte(templates.RenderTemplate(cfg, templates.CreateDTO)),
	); err != nil {
		return err
	}
	if err = writeFile(
		filepath.Join(ohsPlDir, fmt.Sprintf("update-%s.go", cfg.AggLowerCase)),
		[]byte(templates.RenderTemplate(cfg, templates.UpdateDTO)),
	); err != nil {
		return err
	}
	if err = writeFile(
		filepath.Join(ohsPlDir, fmt.Sprintf("delete-%s.go", cfg.AggLowerCase)),
		[]byte(templates.RenderTemplate(cfg, templates.DeleteDTO)),
	); err != nil {
		return err
	}
	if err = writeFile(
		filepath.Join(ohsPlDir, fmt.Sprintf("list-%ss.go", cfg.AggLowerCase)),
		[]byte(templates.RenderTemplate(cfg, templates.ListDTO)),
	); err != nil {
		return err
	}
	if err = writeFile(
		filepath.Join(ohsPlDir, fmt.Sprintf("describe-%s.go", cfg.AggLowerCase)),
		[]byte(templates.RenderTemplate(cfg, templates.DescribeDTO)),
	); err != nil {
		return err
	}
	if err = writeFile(
		filepath.Join(ohsPlAdapterDir, defaultFileName),
		[]byte(templates.RenderTemplate(cfg, templates.OHSAdapter)),
	); err != nil {
		return err
	}

	if err = writeFile(
		filepath.Join(appserviceDir, defaultFileName),
		[]byte(templates.RenderTemplate(cfg, templates.ApplicationService)),
	); err != nil {
		return err
	}

	if err = writeFile(
		filepath.Join(controllerDir, defaultFileName),
		[]byte(templates.RenderTemplate(cfg, templates.Controller)),
	); err != nil {
		return err
	}

	if err = writeFile(
		filepath.Join(routersDir, defaultFileName),
		[]byte(templates.RenderTemplate(cfg, templates.Route)),
	); err != nil {
		return err
	}

	return
}

func generateDomainLayer(cfg *templates.DomainConfig, rootPath string) (err error) {
	defaultFileName := fmt.Sprintf("%s.go", cfg.AggLowerCase)
	for _, dir := range []string{"agg", "entity", "factory", "service"} {
		err = mkdir(filepath.Join(rootPath, "domain", cfg.BoundedContextLowerCase, cfg.AggLowerCase, dir))
		if err != nil {
			return err
		}
	}

	// TODO 如果这个文件代表的是聚合根实体的话，那不要放在entity目录里，而是应该放在agg目录里；要么就干脆去掉agg目录，然后文件名改为defaultFileName+"-agg"
	if err = writeFile(
		filepath.Join(rootPath, "domain", cfg.BoundedContextLowerCase, cfg.AggLowerCase, "entity", defaultFileName),
		[]byte(templates.RenderTemplate(cfg, templates.Entity)),
	); err != nil {
		return err
	}
	if err = writeFile(
		filepath.Join(rootPath, "domain", cfg.BoundedContextLowerCase, cfg.AggLowerCase, "service", defaultFileName),
		[]byte(templates.RenderTemplate(cfg, templates.Service)),
	); err != nil {
		return err
	}

	return
}

func generateAntiCorruptionLayer(cfg *templates.DomainConfig, rootPath string) (err error) {
	defaultFileName := fmt.Sprintf("%s.go", cfg.AggLowerCase)
	portDir := filepath.Join(rootPath, "acl/port/repository", cfg.BoundedContextLowerCase)
	adapterDir := filepath.Join(rootPath, "acl/adapter/repository/postgres", cfg.BoundedContextLowerCase, cfg.AggLowerCase)

	if err = mkdir(portDir); err != nil {
		return err
	}
	if err = mkdir(adapterDir); err != nil {
		return err
	}

	if err = writeFile(
		filepath.Join(portDir, defaultFileName),
		[]byte(templates.RenderTemplate(cfg, templates.Repository)),
	); err != nil {
		return err
	}
	if err = writeFile(
		filepath.Join(adapterDir, defaultFileName),
		[]byte(templates.RenderTemplate(cfg, templates.RepositoryImpl)),
	); err != nil {
		return err
	}

	return
}

func mkdir(path string) (err error) {
	return os.MkdirAll(path, 0755)
}

func writeFile(path string, content []byte) (err error) {
	return os.WriteFile(path, content, 0644)
}
