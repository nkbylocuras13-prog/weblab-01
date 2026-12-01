# 1. Sin credenciales -> 401
GET http://192.168.57.11/privado/
Host: apolo.olimpo.test
HTTP 401

# 2. Con clave correcta -> 200
GET http://192.168.57.11/privado/
Host: apolo.olimpo.test
[BasicAuth]
alumno: {{ clave }}
HTTP 200
[Asserts]
body contains "Contenido privado de Apolo"

# 3. Con clave incorrecta -> 401
GET http://192.168.57.11/privado/
Host: apolo.olimpo.test
[BasicAuth]
alumno: incorrecta
HTTP 401

# 4. Restricción por IP: el host (192.168.57.1) está denegado -> 403
GET http://192.168.57.11/solo-ip/
Host: apolo.olimpo.test
HTTP 403

# 5. Restricción por dominio: el host no es de olimpo.test -> 200
GET http://192.168.57.11/solo-dominio/
Host: apolo.olimpo.test
HTTP 200
[Asserts]
body contains "Acceso permitido"