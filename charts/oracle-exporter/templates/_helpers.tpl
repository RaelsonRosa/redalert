{{- define "oracle-exporter.name" -}}
{{- default .Chart.Name .Values.nameOverride -}}
{{- end -}}

{{- define "oracle-exporter.fullname" -}}
{{- printf "%s-%s" (include "oracle-exporter.name" .) .Release.Namespace | trunc 63 | trimSuffix "-" -}}
{{- end -}}
