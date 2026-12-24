# Everything that differs from the official app. All other fields, including
# "version" and "image", are taken over unchanged.
.name = "Zigbee2MQTT_OG"
| .panel_title = "Zigbee2MQTT_OG"
| .slug = "zigbee2mqtt_og"
| .description = "Second Zigbee2MQTT instance (unofficial, uses the official images)"
| .url = "https://github.com/MarDuer/hassio-zigbee2mqtt-og"
| .options.data_path = "/config/zigbee2mqtt_og"
| .options.mqtt.base_topic = "zigbee2mqtt_og"
| .ports["8485/tcp"] = 8486
