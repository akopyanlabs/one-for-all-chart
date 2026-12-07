{{/*
Fully qualified application name (release name, with override support)
*/}}
{{- define "ofa.fullname" -}}
{{- if .Values.global.fullnameOverride }}
{{- .Values.global.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
  {{- $name := default .Release.Name .Values.global.nameOverride }}
  {{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
  {{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
  {{- end }}
{{- end }}
{{- end }}

{{/*
chart metadata label
*/}}
{{- define "ofa.chart" -}}
{{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common selector labels — SHOULD NOT contain redundant fields
*/}}
{{- define "ofa.selectorLabels" -}}
app.kubernetes.io/part-of: {{ .Release.Name }}
{{- end }}

{{/*
Standard production-grade labels
*/}}
{{- define "ofa.labels" -}}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ include "ofa.chart" . }}
app.kubernetes.io/part-of: {{ .Values.global.partOf | default .Release.Name }}
{{- if .Values.global.customLabels }}
{{- range $key, $value := .Values.global.customLabels }}
{{ $key }}: {{ tpl (toString $value) $ | quote }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Reusable annotations block for workload resources and pod templates.
Pass-through merge of user annotations (extra → higher priority)
and global.customAnnotations. No magic: what you write is what renders.
Parameters:
  root:  root . context
  extra: additional map of annotations (e.g. app.annotations)
*/}}
{{- define "ofa.annotations" -}}
{{- $root := .root -}}
{{- $merged := merge (dict) (.extra | default (dict)) $root.Values.global.customAnnotations -}}
{{- with $merged }}
annotations:
  {{- range $key, $value := . }}
  {{ $key }}: {{ tpl (toString $value) $root | quote }}
  {{- end }}
{{- end }}
{{- end }}