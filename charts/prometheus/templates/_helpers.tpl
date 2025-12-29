{{- define "prometheus.name" -}}
{{- default .Chart.Name .Values.nameOverride -}}
{{- end -}}

{{- define "prometheus.fullname" -}}
{{- printf "%s-%s" (include "prometheus.name" .) .Release.Namespace | trunc 63 | trimSuffix "-" -}}
{{- end -}}
