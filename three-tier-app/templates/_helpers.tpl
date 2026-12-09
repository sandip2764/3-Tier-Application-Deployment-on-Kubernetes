{{/*
Expand the name of the chart.
*/}}
{{- define "three-tier-app.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "three-tier-app.fullname" -}}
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
Chart name and version label.
*/}}
{{- define "three-tier-app.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels.
*/}}
{{- define "three-tier-app.labels" -}}
helm.sh/chart: {{ include "three-tier-app.chart" . }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/part-of: {{ include "three-tier-app.name" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
{{- end }}

{{/*
Tier selector labels.
*/}}
{{- define "three-tier-app.databaseSelectorLabels" -}}
app.kubernetes.io/name: {{ include "three-tier-app.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/component: database
role: database
{{- end }}

{{- define "three-tier-app.backendSelectorLabels" -}}
app.kubernetes.io/name: {{ include "three-tier-app.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/component: backend
role: backend
{{- end }}

{{- define "three-tier-app.frontendSelectorLabels" -}}
app.kubernetes.io/name: {{ include "three-tier-app.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/component: frontend
role: frontend
{{- end }}

{{/*
Resource names per tier.
*/}}
{{- define "three-tier-app.databaseName" -}}
{{- printf "%s-postgres" (include "three-tier-app.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "three-tier-app.databaseSecretName" -}}
{{- printf "%s-postgres-secret" (include "three-tier-app.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "three-tier-app.backendName" -}}
{{- printf "%s-backend" (include "three-tier-app.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "three-tier-app.frontendName" -}}
{{- printf "%s-frontend" (include "three-tier-app.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}
