extends RefCounted
const TIDES := [1, 2, 3, 2, 1, 2]
const DEPTHS := [1, 2]
const DAYS := [
 [{"name":"새벽호", "draft":2,"length":1,"arrival":0,"due":2}, {"name":"청해호", "draft":3,"length":2,"arrival":1,"due":4}, {"name":"등대호", "draft":4,"length":1,"arrival":2,"due":5}],
 [{"name":"은갈매기", "draft":3,"length":2,"arrival":0,"due":2}, {"name":"남풍호", "draft":4,"length":1,"arrival":2,"due":3}, {"name":"해초호", "draft":2,"length":2,"arrival":1,"due":4}, {"name":"소금호", "draft":3,"length":1,"arrival":4,"due":5}],
 [{"name":"물결호", "draft":4,"length":1,"arrival":1,"due":2}, {"name":"일출호", "draft":3,"length":2,"arrival":0,"due":2}, {"name":"진주호", "draft":2,"length":2,"arrival":1,"due":4}, {"name":"밤섬호", "draft":3,"length":1,"arrival":3,"due":5}, {"name":"푸른호", "draft":4,"length":1,"arrival":2,"due":5}]
]
var day := 1
var boats: Array = []
var placements: Array = []
var departed: Array = []
var tick := 0
var trust := 3
var score := 0
var completed := false
var failed := false
var rewind_available := true
var last_snapshot: Dictionary = {}
func _init() -> void:
 load_day(1)
func load_day(number: int) -> void:
 day = number
 boats = DAYS[number - 1].duplicate(true)
 placements.clear()
 departed.clear()
 for i in boats.size():
  placements.append([])
  departed.append(false)
 tick = 0
 completed = false
 failed = false
 rewind_available = true
 last_snapshot = {}
func legal(index: int, berth: int, start: int) -> bool:
 if index < 0 or index >= boats.size() or berth < 0 or berth > 1 or not placements[index].is_empty() or departed[index]:
  return false
 var b: Dictionary = boats[index]
 if start < maxi(tick, b.arrival) or start + b.length > 6:
  return false
 for t in range(start, start + b.length):
  if DEPTHS[berth] + TIDES[t] < b.draft:
   return false
  for j in placements.size():
   if j != index and not placements[j].is_empty() and placements[j][0] == berth and t >= placements[j][1] and t < placements[j][1] + boats[j].length:
    return false
 return true
func assign(index: int, berth: int, start: int) -> bool:
 if not legal(index, berth, start):
  return false
 placements[index] = [berth, start]
 return true
func cancel(index: int) -> bool:
 if index < 0 or index >= boats.size() or placements[index].is_empty() or departed[index]:
  return false
 if placements[index][1] < tick:
  return false
 placements[index] = []
 return true
func advance() -> bool:
 if completed or failed or tick >= 6:
  return false
 if rewind_available:
  last_snapshot = {"tick":tick,"trust":trust,"score":score,"departed":departed.duplicate(),"completed":completed,"failed":failed}
  # A single rewind returns to the most recent step, not the start of day.
 for i in boats.size():
  if not placements[i].is_empty() and not departed[i] and placements[i][1] + boats[i].length - 1 == tick:
   departed[i] = true
   if tick <= boats[i].due:
    score += 2
   else:
    trust -= 1
 tick += 1
 if trust <= 0:
  failed = true
  return true
 if tick == 6:
  for i in boats.size():
   if not departed[i]:
    trust -= 1
    departed[i] = true
  completed = trust > 0
 failed = trust <= 0
 return true
func rewind() -> bool:
 if not rewind_available or last_snapshot.is_empty():
  return false
 tick = last_snapshot.tick
 trust = last_snapshot.trust
 score = last_snapshot.score
 departed = last_snapshot.departed.duplicate()
 completed = last_snapshot.completed
 failed = last_snapshot.failed
 rewind_available = false
 last_snapshot = {}
 return true
func find_solution() -> Array:
 return _search(0)
func _search(index: int) -> Array:
 if index == boats.size():
  return []
 for berth in 2:
  for start in 6:
   if legal(index, berth, start) and start + boats[index].length - 1 <= boats[index].due:
    placements[index] = [berth, start]
    var rest := _search(index + 1)
    placements[index] = []
    if rest.size() == boats.size() - index - 1:
     rest.push_front([berth, start])
     return rest
 return []
