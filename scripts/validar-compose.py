"""Comprueba las condiciones de seguridad del Compose resuelto, sin mostrar credenciales."""
import json
import sys


def require(condition, message):
    if not condition:
        raise SystemExit(message)


environment, = sys.argv[1:]
compose = json.load(sys.stdin)
for name, service in compose["services"].items():
    ref = service.get("image", "").rsplit("/", 1)[-1].partition("@")[0]
    tag = ref.partition(":")[2]
    require(tag != "latest" and (tag or "@sha256:" in service.get("image", "")),
            f"{name}: fija la versión o el digest de la imagen")
    require(service.get("healthcheck", {}).get("test") and not service["healthcheck"].get("disable"),
            f"{name}: falta un healthcheck activo")
    require(service.get("restart") == "unless-stopped", f"{name}: falta política de reinicio")
    require(service.get("mem_limit") and service.get("cpus"), f"{name}: faltan límites de recursos")
    ports = service.get("ports", [])
    require(name == "gateway" or not ports, f"{name}: sólo el proxy puede publicar puertos")
    if environment == "dev":
        require(all(port.get("host_ip") == "127.0.0.1" for port in ports),
                f"{name}: los puertos de desarrollo deben quedar en loopback")

for network in ("app_net", "data_net"):
    require(compose["networks"][network].get("internal"), f"{network}: debe ser interna")
require(set(compose["services"]["postgres"]["networks"]) == {"data_net"},
        "postgres: debe quedar sólo en data_net")
print(f"{environment}: imágenes, salud, reinicios, límites y redes válidos")
