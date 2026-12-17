{{- define "laravel-app.fullname" -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "laravel-app.labels" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version }}
{{- end -}}

{{- define "laravel-app.selector" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{- define "laravel-app.secretName" -}}
{{- if .Values.secrets.create -}}{{ include "laravel-app.fullname" . }}-secrets{{- else -}}{{ required "secrets.existingSecret é obrigatório quando secrets.create=false" .Values.secrets.existingSecret }}{{- end -}}
{{- end -}}

{{/* Bloco reutilizado por app, worker e migrate */}}
{{- define "laravel-app.phpContainer" -}}
image: "{{ .Values.image.app.repository }}:{{ .Values.image.app.tag }}"
imagePullPolicy: {{ .Values.image.pullPolicy }}
envFrom:
  - configMapRef:
      name: {{ include "laravel-app.fullname" . }}-env
volumeMounts:
  - name: segredos
    mountPath: /run/secrets
    readOnly: true
{{- end -}}

{{- define "laravel-app.secretVolume" -}}
- name: segredos
  secret:
    secretName: {{ include "laravel-app.secretName" . }}
{{- end -}}
