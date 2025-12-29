{{- define "grafana.name" -}}
{{- default .Chart.Name .Values.nameOverride -}}
{{- end -}}

{{- define "grafana.fullname" -}}
{{- printf "%s-%s" (include "grafana.name" .) .Release.Namespace | trunc 63 | trimSuffix "-" -}}
{{- end -}}
