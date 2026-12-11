cat >> "$(R RHOME)/etc/Rprofile.site" <<'EOF'

# URL publique de l'application sur le port 8501, calculée à l'ouverture de la session RStudio
setHook("rstudio.sessionInit", function(newSession) {
  tryCatch({
    url <- rstudioapi::translateLocalUrl("http://127.0.0.1:8501/", absolute = TRUE)
    writeLines(url, file.path(Sys.getenv("HOME"), "url_app_8501.txt"))
    # Appel à l'API de la whitelist ici, si elle en a une

    rs_url_port <- function(port, token = Sys.getenv("RS_PORT_TOKEN"), base_url = NULL) {
      if (!grepl("^[0-9a-fA-F]{12}$", token)) {
        stop("RS_PORT_TOKEN absent ou au format inattendu : '", token, "'.", call. = FALSE)
      }
      if (length(port) != 1 || is.na(port) || port != round(port) || port < 1 || port > 65535) {
        stop("Port invalide : ", port, call. = FALSE)
      }
    
      # Les entiers R sont limités à 2^31 - 1 et bitwXor() ne travaille que sur ces entiers.
      # La clé (32 bits) est donc découpée en deux moitiés de 16 bits, traitées séparément.
      hex <- function(x) strtoi(x, base = 16L)
      multiplicateur <- hex(substr(token, 1, 4))
      cle_haut       <- hex(substr(token, 5, 8))
      cle_bas        <- hex(substr(token, 9, 12))
    
      # Algorithme de RStudio Server (UrlPorts.cpp) : ((port * 8854) %% 65535 * multiplicateur) XOR clé
      # Calcul en doubles : le produit reste inférieur à 2^32, donc exact.
      port_masque <- (as.numeric(port) * 8854) %% 65535
      produit     <- port_masque * multiplicateur
    
      haut <- bitwXor(as.integer(produit %/% 65536), cle_haut)
      bas  <- bitwXor(as.integer(produit %% 65536),  cle_bas)
    
      chemin <- sprintf("p/%04x%04x/", haut, bas)
    
      if (is.null(base_url)) chemin else paste0(sub("/+$", "", base_url), "/", chemin)
    }

    writeLines(rs_url_port(8501), file.path(Sys.getenv("HOME"), "url_app_8501_v2.txt"))


    
  }, error = function(e) message("URL de l'app non calculée : ", conditionMessage(e)))
}, action = "append")
EOF
