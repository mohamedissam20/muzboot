# Application module

The module scaffold contains the shared controller, Data source seams, a
repository seam, module routing, and module dependency registration. Its Data
sources and repository have no operations yet. Feature code will be added in a
separate task under `features/`.

```text
application/
  core/
    components/
    controller/
    dependency_injection/
    main/
    routes/
    styles/
  data/
    data_source/
      local/
      remote/
    repository_implementation/
  domain/
    repository_abstraction/
  features/
```

Application-wide components belong in Core when multiple Application features
share them. Styles stay in this module only when Application owns them.
