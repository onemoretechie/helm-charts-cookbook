{{/* Helpers for the dependencies chart. */}}

{{- define "dependencies.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "dependencies.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{- define "dependencies.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "dependencies.selectorLabels" -}}
app.kubernetes.io/name: {{ include "dependencies.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{- define "dependencies.labels" -}}
helm.sh/chart: {{ include "dependencies.chart" . }}
{{ include "dependencies.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/part-of: onemoretechie-cookbook
app.kubernetes.io/component: web
{{- end -}}

{{/*
  Hostname for the Redis service the subchart will render.
  Because the dependency uses `alias: cache`, the rendered Redis Service name
  is `<release>-cache-master`, NOT `<release>-redis-master`.
*/}}
{{- define "dependencies.redisHost" -}}
{{- printf "%s-cache-master" .Release.Name -}}
{{- end -}}
