extends MarginContainer

func _ready() -> void:
	%HostIP.text = get_local_ip()

func get_local_ip():
	var addresses = IP.get_local_addresses()

	for ip in addresses:
		if ip.contains(":"):
			continue # Skip IPv6

		if ip.begins_with("127."):
			continue # Skip localhost

		return ip

	return "No IP found"
