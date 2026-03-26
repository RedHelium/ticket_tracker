import config.{type ApplicationConfig}
import errors.{type ApplicationConfigError}
import gleam/erlang/process
import gleam/otp/static_supervisor
import pog

pub fn connect_db(
  config: ApplicationConfig,
  pool_name: process.Name(pog.Message),
) -> Result(pog.Connection, ApplicationConfigError) {
  let pool_child =
    pog.default_config(pool_name)
    |> pog.host(config.db.host)
    |> pog.port(config.db.port)
    |> pog.database(config.db.database)
    |> pog.user(config.db.username)
    |> pog.password(config.db.password)
    |> pog.pool_size(10)
    |> pog.supervised

  let assert Ok(_) =
    static_supervisor.new(static_supervisor.OneForOne)
    |> static_supervisor.add(pool_child)
    |> static_supervisor.start

  Ok(pog.named_connection(pool_name))
}
