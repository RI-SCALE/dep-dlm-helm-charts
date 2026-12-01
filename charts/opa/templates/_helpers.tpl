{{/*
Expand the name of the chart.
*/}}
{{- define "opa.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "opa.fullname" -}}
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
{{- define "opa.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "opa.labels" -}}
helm.sh/chart: {{ include "opa.chart" . }}
{{ include "opa.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "opa.selectorLabels" -}}
app.kubernetes.io/name: {{ include "opa.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Policy bundle reference: by digest when set, else by tag.
*/}}
{{- define "opa.bundleRef" -}}
{{- $b := .Values.policyBundle }}
{{- if $b.digest }}
{{- printf "%s@%s" $b.ref $b.digest }}
{{- else if $b.version }}
{{- printf "%s:%s" $b.ref $b.version }}
{{- else }}
{{- fail "policyBundle.enabled needs policyBundle.digest or policyBundle.version" }}
{{- end }}
{{- end }}

{{/*
Rolls the pods when the bundle or the inline data changes. An existing
ConfigMap isn't seen here: set podAnnotations from the parent chart instead.
*/}}
{{- define "opa.policyChecksum" -}}
{{- dict "bundle" .Values.policyBundle "data" .Values.policyData | toJson | sha256sum }}
{{- end }}
