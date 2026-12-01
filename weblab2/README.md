# Laboratorio Web 2
 
Autor: Enrique Olmedo Muñoz (ASIR)
 
**Diferencias respecto al enunciado**
 
- El enunciado usa `/var/www/apolo/html`, pero mi `DocumentRoot` es `/var/www/apolo.olimpo.test`. 
- El enunciado escribe `soloip` y `solodominio` en algunos comandos; los directorios correctos son `solo-ip` y `solo-dominio`.
- Los `.conf` de los sitios que copia `apache2-provision.sh` están en `files/mercurio.olimpo.test/`. Las páginas web (y el `.htaccess`) están en `files/apolo.olimpo.test/`, que Vagrant monta en `/var/www/apolo.olimpo.test`.
 
## 1. Configuración inicial

### 1. Inicio / Preparación del entorno
![Captura 1](./caps/1.png)


### 2. Configuración / Edición de archivos
![Captura 2](./caps/2.png)


### 3. Ejecución / Despliegue
![Captura 3](./caps/3.png)


### 4. Comprobación intermedia
![Captura 4](caps/4.png)


### 5. Ajuste / Prueba adicional
![Captura 5](./caps/5.png)


### 6. Salida de terminal / Logs o estado
![Captura 6](./caps/6.png)

### 7. Verificación de red / Servicio
![Captura 7](./caps/7.png)


### 8. Detalle de configuración o respuesta
![Captura 8](./caps/8.png)


### 9. Listado extenso / Salida detallada
![Captura 9](./caps/9.png)


### 10. Verificación final / Funcionamiento correcto
![Captura 10](./caps/10.png)

 
## 2. Configuración modular
 
### 2.1 Tipos de módulos
 
Los módulos estáticos (compilados) se listan con `apache2ctl -l`. Los dinámicos son enlaces simbólicos en `mods-enabled` que apuntan a `mods-available`:
 
`sudo apache2ctl -l
ls -l /etc/apache2/mods-enabled/`
 
![Módulos estáticos y habilitados](./caps/11.png)
 
El módulo `alias` se carga con `LoadModule` (fichero `.load`), y las directivas que aplica van en el `.conf`:
 
```bash
cat /etc/apache2/mods-available/alias.load
cat /etc/apache2/mods-available/alias.conf
```
 
![alias.load y alias.conf](./caps/12.png))
 
### 2.2 Habilitar y deshabilitar módulos
 
Los módulos disponibles para cargar están en `/usr/lib/apache2/modules`. Para probar `a2dismod` y `a2enmod` se deshabilita y vuelve a habilitar `status`:
 
```bash
ls /usr/lib/apache2/modules/
sudo a2dismod status
sudo a2enmod status
sudo systemctl restart apache2
```
 
![Módulos disponibles y a2dismod/a2enmod](./caps/13.png)
 
### 2.3 Buscar módulos en Debian
 
```bash
apt search libapache2-mod
```
 
![Búsqueda de módulos adicionales](./caps/14.png)
 
---
 
## 3. Los archivos `.htaccess`
 
El nombre del fichero lo fija `AccessFileName` en `apache2.conf`. La protección de los ficheros `.ht*` (en Debian con `FilesMatch`) y los valores de `AllowOverride` por defecto:
 
```bash
grep -n "AccessFileName" /etc/apache2/apache2.conf
grep -n -A3 '\^\\\.ht' /etc/apache2/apache2.conf
grep -n -B2 -A4 "AllowOverride" /etc/apache2/apache2.conf
```
 
![AccessFileName, FilesMatch y AllowOverride](./caps/15.png)
 
Por defecto `AllowOverride` es `None` en `/` y `/var/www/`, así que los `.htaccess` se ignoran hasta que un bloque `<Directory>` lo cambie.
 
---
 
## 4. Autenticación y autorización
 
### 4.4 `htpasswd`
 
Ejemplo de creación de un fichero de contraseñas fuera del sitio. Sin opciones usa MD5 (`$apr1$`); en la actividad se usa `-B` (bcrypt, `$2y$`), que es más seguro:
 
```bash
htpasswd -c /tmp/ejemplo.htpasswd maria
cat /tmp/ejemplo.htpasswd
```
 
![Ejemplo de htpasswd](./caps/16.png)
 
---
 
## 5. Proteger un directorio con `.htaccess`
 
### 5.1 Preparar el directorio y permitir `.htaccess`
 
El directorio `privado/` se crea en `files/apolo.olimpo.test/privado/`, montado en la VM:
 
```bash
ls -ld /var/www/apolo.olimpo.test/privado
```
 
![Directorio privado](./caps/17.png)
 
En `files/mercurio.olimpo.test/apolo.olimpo.test.conf` se añade, dentro del `<VirtualHost>`, el bloque que permite al `.htaccess` configurar la autenticación (`AuthConfig`):
 
```apache
<Directory /var/www/apolo.olimpo.test/privado>
    AllowOverride AuthConfig
    Require all granted
</Directory>
```
 
Se aplica con `vagrant provision web` (el script copia el `.conf` y reinicia Apache) y se comprueba la sintaxis:
 
```bash
sudo apache2ctl configtest
sudo systemctl reload apache2
```
 
![Provisioning, configtest y reload](./caps/18.png)
 
### 5.1.1 Crear el usuario y configurar `.htaccess`
 
El fichero de contraseñas se guarda fuera del `DocumentRoot`, con bcrypt, legible solo por root y por el grupo `www-data` (el usuario con el que corre Apache):
 
```bash
sudo htpasswd -cB /etc/apache2/.htpasswd-apolo alumno
sudo chown root:www-data /etc/apache2/.htpasswd-apolo
sudo chmod 640 /etc/apache2/.htpasswd-apolo
```
 
![Creación del fichero de contraseñas](./caps/19.png)
 
`privado/.htaccess`:
 
```apache
AuthType Basic
AuthName "Acceso privado de Apolo"
AuthUserFile /etc/apache2/.htpasswd-apolo
Require valid-user
```
 
![Contenido de privado/ y .htaccess](caps/priv-htaccess.png)
 
> **Nota:** `.htpasswd-apolo` vive en `/etc/apache2/`, fuera del repositorio, y no se conserva al recrear la VM. Sin él, Apache devuelve `500` (`AH01620: Could not open password file`). Por eso se crea desde `apache2-provision.sh` (apartado 8).
 
### 5.2 Comprobar el acceso
 
Sin credenciales, `401 Unauthorized`:
 
```bash
curl -i http://apolo.olimpo.test/privado/
```
 
![401 sin credenciales](caps/priv-401.png)
 
Con el usuario y su contraseña, `200 OK` y el contenido de la página:
 
```bash
curl -i -u alumno http://apolo.olimpo.test/privado/
```
 
![200 con credenciales](caps/priv-200.png)
 
Con una contraseña incorrecta, de nuevo `401`:
 
```bash
curl -i -u alumno:incorrecta http://apolo.olimpo.test/privado/
```
 
![401 con clave incorrecta](caps/priv-401-mala.png)
 
---
 
## 6. Restringir el acceso a una página por IP
 
### 6.1 Crear la página
 
Se crea `files/apolo.olimpo.test/solo-ip/index.html` con el texto `Acceso permitido desde esta IP`.
 
### 6.2 Configurar la restricción
 
En `files/mercurio.olimpo.test/apolo.olimpo.test.conf` se añade un bloque solo para `solo-ip`. `<RequireAll>` exige que se cumplan todas las condiciones: se permite a todos salvo a la IP del host (`192.168.57.1`). Así la restricción no afecta al resto del sitio:
 
```apache
<Directory /var/www/apolo.olimpo.test/solo-ip>
    <RequireAll>
        Require all granted
        Require not ip 192.168.57.1
    </RequireAll>
</Directory>
```
 
```bash
sudo apache2ctl configtest
sudo systemctl reload apache2
```
 
![Configuración y configtest](caps/ip-config.png)
 
### 6.3 Comprobar desde el host
 
Se indica la cabecera `Host` para que Apache elija el VirtualHost correcto. Apache recibe la petición desde `192.168.57.1`, por lo que responde `403 Forbidden`:
 
```powershell
curl.exe -i -H "Host: apolo.olimpo.test" http://192.168.57.11/solo-ip/
```
 
![403 desde el host](caps/ip-403.png)
 
### 6.4 Comprobar desde el servidor DNS
 
Con `curl` instalado en `ns1`, la petición llega desde `192.168.57.10`, que no coincide con la IP denegada: `200 OK`.
 
```bash
curl -i http://apolo.olimpo.test/solo-ip/
```
 
![200 desde el servidor DNS](caps/ip-200.png)
 
> **Incidencia durante las pruebas:** había dos parejas de VMs con las mismas IPs (`192.168.57.10` y `.11`) y las peticiones del host las contestaba una copia antigua (daba `404`). Se apagó y eliminó la copia sobrante (`VBoxManage unregistervm --delete`) y se comprobó con `VBoxManage list runningvms` que solo quedaba la pareja del proyecto.
 
---
 
## 7. Restringir el acceso a una página por dominio
 
### 7.1 Preparar la página
 
Se crea `files/apolo.olimpo.test/solo-dominio/index.html` con el texto `Acceso permitido`.
 
### 7.2 Comprobar la resolución inversa
 
Desde `web` se comprueba que la IP del servidor DNS se resuelve como `ns1.olimpo.test` (registro `PTR` de la zona inversa) y que ese nombre vuelve a `192.168.57.10` (registro `A` de la zona directa):
 
```bash
dig -x 192.168.57.10 +short
dig ns1.olimpo.test +short
```
 
![Resolución inversa y directa](caps/dominio-ptr.png)
 
### 7.3 Configurar y probar la restricción
 
Se añade en el `.conf` un bloque solo para `solo-dominio`. `Require not host olimpo.test` rechaza a los clientes cuyo nombre, obtenido por DNS inverso, pertenece al dominio `olimpo.test`:
 
```apache
<Directory /var/www/apolo.olimpo.test/solo-dominio>
    <RequireAll>
        Require all granted
        Require not host olimpo.test
    </RequireAll>
</Directory>
```
 
![Configuración y configtest](caps/dominio-config.png)
 
Desde `ns1` (`ns1.olimpo.test`), `403 Forbidden`:
 
```bash
curl -i http://apolo.olimpo.test/solo-dominio/
```
 
![403 desde el servidor DNS](caps/dominio-403.png)
 
Desde el host, que no tiene nombre en `olimpo.test`, `200 OK`:
 
```powershell
curl.exe -i -H "Host: apolo.olimpo.test" http://192.168.57.11/solo-dominio/
```
 
![200 desde el host](caps/dominio-200.png)
 
---
 
## 8. Automatización y comprobación con Hurl
 
### 8.1 Automatización
 
Para que la configuración sobreviva a recrear las VMs:
 
- `apache2-provision.sh` habilita los módulos `auth_basic`, `authn_file` y `authz_user`, y crea `/etc/apache2/.htpasswd-apolo` con `htpasswd -cbB` (bcrypt), propietario `root:www-data` y permisos `640`.
- `dns-provision.sh` instala `curl`, necesario para las pruebas desde `ns1`.
- Los bloques `<Directory>` de `privado`, `solo-ip` y `solo-dominio` están en `files/mercurio.olimpo.test/apolo.olimpo.test.conf`, y las páginas y el `.htaccess` en `files/apolo.olimpo.test/`.
```bash
a2enmod auth_basic authn_file authz_user
htpasswd -cbB /etc/apache2/.htpasswd-apolo alumno 'CLAVE'
chown root:www-data /etc/apache2/.htpasswd-apolo
chmod 640 /etc/apache2/.htpasswd-apolo
```
 
La clave del usuario `alumno` es una clave de prueba, solo para este laboratorio (queda en el repositorio dentro del script).
 
![Provisioning y comprobación](caps/auto-provision.png)
 
### 8.2 Pruebas con Hurl
 
`test-seguridad.hurl` comprueba desde el host, con la cabecera `Host: apolo.olimpo.test`:
 
| Prueba | Resultado esperado |
|---|---|
| `/privado/` sin credenciales | 401 |
| `/privado/` con clave correcta | 200 |
| `/privado/` con clave incorrecta | 401 |
| `/solo-ip/` desde el host | 403 |
| `/solo-dominio/` desde el host | 200 |
 
La clave se pasa como variable para que no quede escrita en el `.hurl`:
 
```powershell
hurl --test --variable clave=CLAVE test-seguridad.hurl
```
 
![Hurl: 5 peticiones correctas](caps/hurl-ok.png)
 
Para comprobar que la automatización es completa, se destruyó y recreó la VM `web` (`vagrant destroy -f web && vagrant up web`) y las cinco pruebas volvieron a pasar sin intervención manual:
 
![Hurl tras recrear web](caps/hurl-recreada.png)
 
> Hurl se ejecuta desde el host, por lo que cubre el `403` por IP y el `200` por dominio. Las comprobaciones desde `ns1` (`200` en `solo-ip`, `403` en `solo-dominio`) se hicieron a mano en los apartados 6.4 y 7.3. Tras recrear la VM, la primera ejecución tardó unos 15 s (caché de DNS vacía); las siguientes, milisegundos.