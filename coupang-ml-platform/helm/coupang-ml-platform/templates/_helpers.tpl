{{/*
Expand the name of the chart.
*/}}
{{- define "coupang-ml-platform.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "coupang-ml-platform.fullname" -}}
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
{{- define "coupang-ml-platform.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "coupang-ml-platform.labels" -}}
helm.sh/chart: {{ include "coupang-ml-platform.chart" . }}
{{ include "coupang-ml-platform.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/part-of: coupang-ml-platform
{{- end }}

{{/*
Selector labels
*/}}
{{- define "coupang-ml-platform.selectorLabels" -}}
app.kubernetes.io/name: {{ include "coupang-ml-platform.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "coupang-ml-platform.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "coupang-ml-platform.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Generate certificates for webhook
*/}}
{{- define "coupang-ml-platform.gen-certs" -}}
{{- $ca := genCA "coupang-ml-platform-ca" 365 }}
{{- $cert := genSignedCert (include "coupang-ml-platform.fullname" .) nil nil 365 $ca }}
tls.crt: {{ $cert.Cert | b64enc }}
tls.key: {{ $cert.Key | b64enc }}
ca.crt: {{ $ca.Cert | b64enc }}
{{- end }}

{{/*
Common annotations for all resources
*/}}
{{- define "coupang-ml-platform.annotations" -}}
meta.helm.sh/release-name: {{ .Release.Name }}
meta.helm.sh/release-namespace: {{ .Release.Namespace }}
{{- end }}

{{/*
Generate imagePullPolicy
*/}}
{{- define "coupang-ml-platform.imagePullPolicy" -}}
{{- $globalPolicy := .Values.global.imagePullPolicy | default "IfNotPresent" -}}
{{- .imagePullPolicy | default $globalPolicy -}}
{{- end }}

{{/*
Generate full image name
*/}}
{{- define "coupang-ml-platform.image" -}}
{{- $registry := .registry | default .Values.global.imageRegistry -}}
{{- if $registry -}}
{{- printf "%s/%s:%s" $registry .repository .tag -}}
{{- else -}}
{{- printf "%s:%s" .repository .tag -}}
{{- end -}}
{{- end }}

{{/*
Generate resource limits and requests
*/}}
{{- define "coupang-ml-platform.resources" -}}
{{- with .resources }}
resources:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
Generate security context
*/}}
{{- define "coupang-ml-platform.securityContext" -}}
{{- with .Values.securityContext }}
securityContext:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
Generate pod disruption budget
*/}}
{{- define "coupang-ml-platform.pdb" -}}
{{- if .Values.podDisruptionBudget.enabled }}
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: {{ include "coupang-ml-platform.fullname" . }}-{{ .component }}
  namespace: {{ .Values.namespace.name }}
  labels:
    {{- include "coupang-ml-platform.labels" . | nindent 4 }}
    app.kubernetes.io/component: {{ .component }}
spec:
  minAvailable: {{ .Values.podDisruptionBudget.minAvailable }}
  selector:
    matchLabels:
      {{- include "coupang-ml-platform.selectorLabels" . | nindent 6 }}
      app.kubernetes.io/component: {{ .component }}
{{- end }}
{{- end }}