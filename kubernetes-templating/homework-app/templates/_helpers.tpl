{{/*
Expand the name of the chart.
*/}}
{{- define "homework-app.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "homework-app.fullname" -}}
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
{{- define "homework-app.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "homework-app.labels" -}}
helm.sh/chart: {{ include "homework-app.chart" . }}
{{ include "homework-app.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "homework-app.selectorLabels" -}}
app.kubernetes.io/name: {{ include "homework-app.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Базовое имя объектов из namespace
*/}}
{{- define "homework-app.resourceName" -}}
{{- default (include "homework-app.name" .) .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "homework-app.serviceAccountName" -}}
{{- default (include "homework-app.resourceName" .) .Values.serviceAccount.name }}
{{- end }}

{{/*
ServiceAccount для init-metrics (доступ к /metrics kube-apiserver)
*/}}
{{- define "homework-app.monitoringServiceAccountName" -}}
{{- default (printf "%s-monitoring" (include "homework-app.resourceName" .)) .Values.serviceAccount.monitoring.name }}
{{- end }}

{{/*
ServiceAccount для cd (admin в namespace релиза)
*/}}
{{- define "homework-app.cdServiceAccountName" -}}
{{- default (printf "%s-cd" (include "homework-app.resourceName" .)) .Values.serviceAccount.cd.name }}
{{- end }}

{{/*
ConfigMap с файлами приложения
*/}}
{{- define "homework-app.configMapName" -}}
{{- printf "%s-config" (include "homework-app.resourceName" .) }}
{{- end }}

{{/*
PVC с данными приложения (docroot httpd)
*/}}
{{- define "homework-app.pvcName" -}}
{{- printf "%s-data" (include "homework-app.resourceName" .) }}
{{- end }}

{{/*
StorageClass: явное значение из values или StorageClass чарта (fullname)
*/}}
{{- define "homework-app.storageClassName" -}}
{{- default (include "homework-app.fullname" .) .Values.persistence.storageClassName }}
{{- end }}

{{/*
ClusterRole/ClusterRoleBinding с правом get на nonResourceURL /metrics
*/}}
{{- define "homework-app.clusterRoleName" -}}
{{- printf "%s-metrics-reader" (include "homework-app.fullname" .) }}
{{- end }}

{{/*
RoleBinding на ClusterRole admin в namespace релиза
*/}}
{{- define "homework-app.cdRoleBindingName" -}}
{{- printf "%s-cd-admin" (include "homework-app.resourceName" .) }}
{{- end }}
