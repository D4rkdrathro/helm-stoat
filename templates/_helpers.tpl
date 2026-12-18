{{/*
Expand the name of the chart.
*/}}
{{- define "stoat.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "stoat.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "stoat.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "stoat.labels" -}}
helm.sh/chart: {{ include "stoat.chart" . }}
{{ include "stoat.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "stoat.selectorLabels" -}}
app.kubernetes.io/name: {{ include "stoat.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "stoat.serviceAccountName" -}}
{{- if .Values.global.serviceAccount.create }}
{{- default (include "stoat.fullname" .) .Values.global.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.global.serviceAccount.name }}
{{- end }}
{{- end }}

#require S3
{{- define "stoat.validateS3" -}}
{{- $s3 := .Values.stoat.config.files.s3 -}}
{{- $_ := required "stoat.config.files.s3.endpoint is required. Stoat stores uploads in S3-compatible storage (e.g. https://s3.us-west-004.backblazeb2.com)" $s3.endpoint -}}
{{- if not (regexMatch "^https?://" $s3.endpoint) -}}
{{- fail "stoat.config.files.s3.endpoint must start with http:// or https://" -}}
{{- end -}}
{{- $_ := required "stoat.config.files.s3.region is required" $s3.region -}}
{{- $_ := required "stoat.config.files.s3.default_bucket is required" $s3.default_bucket -}}
{{- $_ := required "stoat.config.files.s3.access_key_id is required" $s3.access_key_id -}}
{{- $_ := required "stoat.config.files.s3.secret_access_key is required" $s3.secret_access_key -}}
{{- end -}}