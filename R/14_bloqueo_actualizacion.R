# Base independiente: la transacción no bloquea la consulta de noticias.
fd_base_bloqueo <- 'reportes/fase8/coordinador.sqlite'

fd_actualizacion_activa <- function() {
  if (dir.exists('reportes/fase8/actualizacion_en_curso.lock')) return(TRUE)
  if (!file.exists(fd_base_bloqueo)) return(FALSE)
  con <- DBI::dbConnect(RSQLite::SQLite(), fd_base_bloqueo, flags=RSQLite::SQLITE_RO, synchronous=NULL)
  on.exit(DBI::dbDisconnect(con))
  tryCatch({
    DBI::dbGetQuery(con, 'SELECT count(*) FROM sqlite_master')
    FALSE
  }, error=function(e) {
    if (grepl('database is locked', conditionMessage(e), fixed=TRUE)) return(TRUE)
    stop(e)
  })
}
