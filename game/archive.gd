extends RefCounted

var folder = "user://"

func write(id,data):
	var path = folder+str(id)+".sav"
	var temp = path+".new"
	var f = FileAccess.open(temp, FileAccess.WRITE)
	if not f: return false
	f.store_var(data)
	f.flush()
	var ok = f.get_error()==OK
	f.close()
	if not ok: return false
	if FileAccess.file_exists(path):
		if DirAccess.rename_absolute(path,path+".prev")!=OK: return false
	return DirAccess.rename_absolute(temp,path)==OK

func read(id):
	var path = folder+str(id)+".sav"
	for ext in ["",".new",".prev"]:
		var f = FileAccess.open(path+ext,FileAccess.READ)
		if f:
			var data = f.get_var(false)
			f.close()
			if data is Dictionary and data.get("version",0)==1:
				return data
	return {}
