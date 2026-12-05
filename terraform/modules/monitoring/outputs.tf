output "alarm_id" {
  value = oci_monitoring_alarm.rotation_errors.id
}

output "topic_id" {
  value = oci_ons_notification_topic.alerts.id
}

output "test_surface" {
  value = {
    severity      = oci_monitoring_alarm.rotation_errors.severity
    namespace     = oci_monitoring_alarm.rotation_errors.namespace
    enabled       = oci_monitoring_alarm.rotation_errors.is_enabled
    dest_is_topic = one([for d in oci_monitoring_alarm.rotation_errors.destinations : d]) == oci_ons_notification_topic.alerts.id
  }
}
