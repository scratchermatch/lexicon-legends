extends MarginContainer

var came_from: String

func lock_ip(ip, port) -> void:
	%JoinIPAddress.text = ip
	%JoinPort.value = port
	%JoinIPAddress.editable = false
	%JoinPort.editable = false

func unlock_ip() -> void:
	%JoinIPAddress.editable = true
	%JoinPort.editable = true
