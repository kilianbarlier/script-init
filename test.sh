cat >> "$(R RHOME)/etc/Rprofile.site" <<'EOF'

# URL publique de l'application sur le port 8501, calculée à l'ouverture de la session RStudio
setHook("rstudio.sessionInit", function(newSession) {
  tryCatch({
    url <- rstudioapi::translateLocalUrl("http://127.0.0.1:8501/", absolute = TRUE)
    writeLines(url, file.path(Sys.getenv("HOME"), "url_app_8501.txt"))
    # Appel à l'API de la whitelist ici, si elle en a une
  }, error = function(e) message("URL de l'app non calculée : ", conditionMessage(e)))
}, action = "append")
EOF
