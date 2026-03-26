import config
import db/connection
import dotenv_gleam
import gleam/erlang/process
import gleam/result

pub fn start_app() {
  let _ = dotenv_gleam.config()
  use app_config <- result.try(config.load_config())
  let pool_name = process.new_name("db_pool")
  let _ = connection.connect_db(app_config, pool_name)
}
