{{- define "zabbix.name" -}}
{{- default .Chart.Name .Values.nameOverride -}}
{{- end -}}

{{- define "zabbix.fullname" -}}
{{- printf "%s-%s" (include "zabbix.name" .) .Release.Namespace | trunc 63 | trimSuffix "-" -}}
{{- end -}}
