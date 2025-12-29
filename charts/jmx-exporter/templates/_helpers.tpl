{{- define "jmx-exporter.name" -}}
{{- default .Chart.Name .Values.nameOverride -}}
{{- end -}}

{{- define "jmx-exporter.fullname" -}}
{{- printf "%s-%s" (include "jmx-exporter.name" .) .Release.Namespace | trunc 63 | trimSuffix "-" -}}
{{- end -}}
