{{/*
Named templates for the named-templates chart.

Conventions:
  - "<chart>.name"          : short app name (chart name, overridable via .Values.nameOverride).
  - "<chart>.fullname"      : release-scoped resource name; never exceeds 63 chars.
  - "<chart>.chart"         : chart label value, e.g. "named-templates-0.1.0".
  - "<chart>.labels"        : full Kubernetes-recommended label set.
  - "<chart>.selectorLabels": the subset of labels used in Deployment selectors.
                              MUST be stable across upgrades.
*/}}

{{/*
Expand the name of the chart.
*/}}
{{- define "named-templates.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create a default fully qualified app name.
If release name already contains the chart name, don't duplicate it.
Truncate to 63 chars because Kubernetes name fields cap at that.
*/}}
{{- define "named-templates.fullname" -}}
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

{{/*
Chart label value: "<name>-<version>" with "+" replaced for K8s label rules.
*/}}
{{- define "named-templates.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Selector labels.
These MUST NOT change between releases or the Deployment will reject the update.
*/}}
{{- define "named-templates.selectorLabels" -}}
app.kubernetes.io/name: {{ include "named-templates.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{/*
Common labels - the full recommended set plus the cookbook marker.
*/}}
{{- define "named-templates.labels" -}}
helm.sh/chart: {{ include "named-templates.chart" . }}
{{ include "named-templates.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/part-of: onemoretechie-cookbook
app.kubernetes.io/component: web
{{- end -}}
