extends Node
## Prices that move. Buy a lot of something and it gets expensive.
## Leave it alone and it drifts back to normal.
##
##   Market.price("Copper")
##   Market.buy("Copper", 10)
##   Market.sell("Copper", 10)

const USUAL := {"Copper": 6.0, "Firewood": 8.0, "Bread": 4.0}
const LOWEST := 0.5    # never under half the usual price
const HIGHEST := 2.5   # never over two and a half times
const PUSH := 0.01     # how hard one item pushes the price
const CALM := 0.02     # how much of the gap closes each second

var pressure: Dictionary = {}   # 1.0 is an ordinary day


func price(item: String) -> float:
	return float(USUAL.get(item, 1.0)) * float(pressure.get(item, 1.0))


func buy(item: String, count: int) -> float:
	return _trade(item, count, 1.0)


func sell(item: String, count: int) -> float:
	return _trade(item, count, -1.0)


## One at a time, so buying a hundred costs more than a hundred times the first one.
func _trade(item: String, count: int, way: float) -> float:
	var total := 0.0
	for i in count:
		total += price(item)
		pressure[item] = clampf(float(pressure.get(item, 1.0)) * (1.0 + PUSH * way), LOWEST, HIGHEST)
	return total


func _process(delta: float) -> void:
	for item in pressure:
		pressure[item] = lerpf(pressure[item], 1.0, 1.0 - exp(-CALM * delta))
