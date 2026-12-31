{{/* Prefix of every object name: <release>-todolist. The release part is cut at 30
     characters so that the longest name (the backup CronJob, 52 at most) stays valid. */}}
{{- define "todolist.fullname" -}}
{{- printf "%s-todolist" (.Release.Name | trunc 30 | trimSuffix "-") -}}
{{- end -}}

{{- define "todolist.labels" -}}
{{ include "todolist.selector" . }}
app.kubernetes.io/name: todolist
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version }}
{{- end -}}

{{/* Labels that select this release's Pods; each use adds its tier. */}}
{{- define "todolist.selector" -}}
app: todolist
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{/* imagePullSecrets of every Pod: the Secret made from registry.* (registry-secret.yaml). */}}
{{- define "todolist.imagePullSecrets" -}}
{{- if .Values.registry.username -}}
imagePullSecrets:
  - name: {{ include "todolist.fullname" . }}-registry
{{- end -}}
{{- end -}}

{{/* The proxy Pods Envoy Gateway runs for this release's Gateway (a NetworkPolicy peer). */}}
{{- define "todolist.envoyPeer" -}}
namespaceSelector:
  matchLabels:
    kubernetes.io/metadata.name: envoy-gateway-system
podSelector:
  matchLabels:
    app.kubernetes.io/name: envoy
    gateway.envoyproxy.io/owning-gateway-name: {{ include "todolist.fullname" . }}
    gateway.envoyproxy.io/owning-gateway-namespace: {{ .Release.Namespace }}
{{- end -}}
