pub type ApplicationConfigError {
  MissingEnvFieldError(String)
  EmptyEnvFieldError(String)
  UnknownError
}
