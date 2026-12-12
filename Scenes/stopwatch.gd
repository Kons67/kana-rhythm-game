extends Label

var start := 0.0

func _ready() -> void:
	start = Time.get_ticks_usec() / 1000000.0
	
func _process(_delta: float) -> void:
	var i := Time.get_ticks_usec() / 1000000.0 - start
	text = "%.2f s" % i
