rs_url_port() {
  local token=${1:-$RS_PORT_TOKEN} port=$2
  local m=$((16#${token:0:4})) k=$((16#${token:4}))
  local t=$(( (port * 8854) % 65535 ))
  printf 'p/%08x/\n' $(( (t * m) ^ k ))
}

rs_url_port "" 8501   # utilise $RS_PORT_TOKEN


echo $RS_PORT_TOKEN


Rscript -e 'rstudioapi::translateLocalUrl("http://127.0.0.1:8501/", absolute = TRUE)'
