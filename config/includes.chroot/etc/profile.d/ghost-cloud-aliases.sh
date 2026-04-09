#!/bin/bash

# Alias para AWS CLI vía Docker
# Mapea la carpeta .aws para persistir credenciales y el directorio actual para trabajar archivos
alias aws='docker run --rm -it -v ~/.aws:/root/.aws -v $(pwd):/aws amazon/aws-cli'

# Alias para Google Cloud CLI vía Docker
# Mapea la configuración de gcloud y el directorio actual
alias gcloud='docker run --rm -it -v ~/.config/gcloud:/root/.config/gcloud -v $(pwd):/workspace google/cloud-sdk gcloud'

# Alias extra por comodidad
alias gsutil='docker run --rm -it -v ~/.config/gcloud:/root/.config/gcloud -v $(pwd):/workspace google/cloud-sdk gsutil'
