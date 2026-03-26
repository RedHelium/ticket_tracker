import envoy
import errors.{
  type ApplicationConfigError, EmptyEnvFieldError, MissingEnvFieldError,
}
import gleam/int
import gleam/option
import gleam/result

pub type ApplicationConfig {
  ApplicationConfig(db: DatabaseConfig)
}

const default_db_port = 5432

pub type DatabaseConfig {
  DatabaseConfig(
    host: String,
    port: Int,
    database: String,
    username: String,
    password: option.Option(String),
  )
}

pub fn load_config() -> Result(ApplicationConfig, ApplicationConfigError) {
  use db <- result.try(init_db())

  Ok(ApplicationConfig(db: db))
}

fn init_db() -> Result(DatabaseConfig, ApplicationConfigError) {
  use db_host <- result.try(read_env_field("DB_HOST"))
  let db_port = case envoy.get("DB_PORT") {
    Ok(raw_port) ->
      case int.parse(raw_port) {
        Ok(port) -> port
        Error(_) -> default_db_port
      }
    Error(_) -> default_db_port
  }
  use db_database <- result.try(read_env_field("DB_NAME"))
  use db_username <- result.try(read_env_field("DB_USER"))
  use db_password <- result.try(read_env_field("DB_PASSWORD"))

  Ok(DatabaseConfig(
    host: db_host,
    port: db_port,
    database: db_database,
    username: db_username,
    password: option.Some(db_password),
  ))
}

fn read_env_field(env_field: String) -> Result(String, ApplicationConfigError) {
  case envoy.get(env_field) {
    Ok(field) ->
      case field {
        "" ->
          Error(EmptyEnvFieldError("Empty value in " <> "'" <> field <> "'"))
        field -> Ok(field)
      }
    _ ->
      Error(MissingEnvFieldError(
        "Missing ENV field: " <> "'" <> env_field <> "'" <> ".",
      ))
  }
}
