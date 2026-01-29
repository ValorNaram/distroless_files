# Controls wether to pull or build image
# Value 'pull': Download image instead of trying to build it.
# Value 'build': Builds image instead of trying to pull it.
# Value 'local': Assume that the image exists locally on the script host and use that without any attempt to build or pull it.
# Values: build|pull|local
WORKER_CONTAINER_IMAGE_SOURCE="build"

# Recreate container even if it already exists
# Values: yes|no
WORKER_CONTAINER_ALWAYS_RECREATE="no"
# Name of the worker container. This is where apache2 and its dependencies gets installed in to be able to collect it and its dependencies.
WORKER_CONTAINER_NAME="distroless-builder-for-apache2"
# Stop but do not remove container at the end.
# Values: yes|no
REMOVE_WORKER_CONTAINER_AT_END="no"

# Name of APT package to install
PACKAGE_INSTALL="apache2"
# List of application paths to collect
# The worker container is based on debian. The APT package installs the apache2 binary to '/usr/sbin/apache2' and its configuration files to '/etc/apache2'. We need to inform the collector to look on these two paths: It copies them and analyzes potential sub dependencies.
LIST_OF_APP_PATHS="/usr/sbin/apache2 /etc/apache2/ /usr/lib/apache2 /etc/mime.types"

# Destination folder on script host where to copy the collected resources needed to run the app.
# e.g. using hardcoded path: DESTINATION_FOLDER_ON_SCRIPT_HOST="distroless_files/apache2/filesystem"
DESTINATION_FOLDER_ON_SCRIPT_HOST="${DIRECTORY_OF_CONFIG_FILE}/filesystem"

# Optional parameter. Array of idempotent custom commands to execute before the application resources including the dependencies will be collected. These commands are being executed in the working directory of the destination folder.
# If `USE_CONTAINER=yes` is set, then these commands are being executed in the container.
# If `USE_CONTAINER=no` is set, then these commands are being executed on the script host.
CUSTOM_COMMANDS_BEFORE_COLLECTION=()

# Optional parameter. Array of idempotent custom commands to execute after all application resources including dependencies have been collected. These commands are being executed in the working directory of the destination folder.
# If `USE_CONTAINER=yes` is set, then these commands are being executed in the container.
# If `USE_CONTAINER=no` is set, then these commands are being executed on the script host
CUSTOM_COMMANDS_AFTER_COLLECTION=(
  "mkdir -p var/run/apache2 var/www/html"
  "chown -R 1000:1000 var/www/html"
  "sed -i -E -e 's/80$/8000/g' -e 's/443$/4430/g' etc/apache2/ports.conf"
  "sed -i -E -e 's/\\$\{APACHE_RUN_USER\}/nonroot/g' -e 's/\\$\{APACHE_RUN_GROUP\}/nonroot/g' -e 's/\\$\{APACHE_RUN_DIR\}/\/var\/run\/apache2/g' -e 's/^PidFile/#PidFile/g' -e 's/^ErrorLog.*?$/ErrorLog \/dev\/stdout/g' etc/apache2/apache2.conf"
  "sed -i -E -e 's/ServerTokens .*?$/ServerTokens Prod/' -e 's/ServerSignature .*?$/ServerSignature Off/' -e 's/^#RedirectMatch 404 \\/\\\.git/RedirectMatch 404 \\/\\\.git/' -e 's/^#RedirectMatch 404 \\/\\\.svn/RedirectMatch 404 \\/\\\.svn/' etc/apache2/conf-enabled/security.conf"
  "if [ -f 'etc/apache2/conf-enabled/other-vhosts-access-log.conf' ]; then rm 'etc/apache2/conf-enabled/other-vhosts-access-log.conf'; fi"
  "if [ -f 'etc/apache2/conf-enabled/serve-cgi-bin.conf' ]; then rm 'etc/apache2/conf-enabled/serve-cgi-bin.conf'; fi"
  "if [ -d 'etc/apache2/sites-available' ]; then rm -r 'etc/apache2/sites-available'; fi"
  "if [ -d 'etc/apache2/sites-enabled' ]; then rm -r 'etc/apache2/sites-enabled'; fi"
)
