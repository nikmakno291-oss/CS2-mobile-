extends Node
class_name MissionManager

signal mission_progress_changed(mission_id: String, progress: int)
signal mission_completed(mission_id: String, reward: int)

var missions: Dictionary = {
	"play_1_match": {"title": "Первый матч", "description": "Сыграть один матч с ботами", "target": 1, "progress": 0, "reward": 100, "completed": false},
	"win_2_matches": {"title": "Победная серия", "description": "Победить в двух матчах", "target": 2, "progress": 0, "reward": 250, "completed": false},
	"complete_3_objectives": {"title": "На задании", "description": "Выполнить три игровые цели", "target": 3, "progress": 0, "reward": 180, "completed": false}
}

func add_progress(mission_id: String, amount: int = 1) -> void:
	if not missions.has(mission_id) or amount <= 0:
		return
	var mission: Dictionary = missions[mission_id]
	if mission["completed"]:
		return
	mission["progress"] = mini(int(mission["progress"]) + amount, int(mission["target"]))
	mission_progress_changed.emit(mission_id, int(mission["progress"]))
	if int(mission["progress"]) >= int(mission["target"]):
		mission["completed"] = true
		mission_completed.emit(mission_id, int(mission["reward"]))

func get_mission_list() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for mission_id in missions:
		var entry: Dictionary = missions[mission_id].duplicate(true)
		entry["id"] = mission_id
		result.append(entry)
	return result
