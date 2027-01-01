extends Node3D
const Art=preload("res://scripts/courier_art.gd")
const Rig=preload("res://scripts/judgment_wing.gd")
var frames=[]
var age=0.

func _ready():
	Art.block(self,Vector3(0,-.12,0),Vector3(.34,.48,.105),"492c20")
	Art.block(self,Vector3(0,0,-.06),Vector3(.38,.09,.04),"c99852")
	for side in [-1,1]:
		Art.bar(self,Vector3(.11*side,-.36,0),Vector3(.19*side,.14,.12),.04,"633c2b")
		var base=Node3D.new()
		add_child(base)
		base.position.x=.128*side
		base.scale.x=side
		var bones=[]
		for j in Rig.BONES.size():
			var joint=Node3D.new()
			base.add_child(joint)
			if j: joint.position=Rig.BONES[j-1]
			base=joint
			bones.append(joint)
			var end=Rig.BONES[j]
			var low=end*.84+Vector3(.035,-.44-.06*j,-.015)
			var root=Vector3(.01,-.07,0)
			Art.sheet(joint,[root,end,low,root+Vector3(0,-.25,0)],"c2a678" if j!=1 else "805438")
			Art.bar(joint,Vector3.ZERO,end,.04,"965c32")
			Art.bar(joint,end,low,.021,"623b22")
			Art.bar(joint,root,low,.012,"d2b88a")
			Art.bar(joint,Vector3.FORWARD*.083,Vector3.BACK*.06,.078,"595860")
			Art.bar(joint,Vector3.FORWARD*.094,Vector3.BACK*.07,.04,"c99852")
			Art.bar(joint,end*.66,end*.75,.049,"c99852")
			if j==int(side>0):
				Art.block(joint,end*.5+Vector3(0,-.16,-.036),Vector3(.15,.103,.015),"644032").rotation.z=.22
			for i in 3:
				var p=end*(.19+i*.29)+Vector3(0,-.14,-.045)
				var d=Vector3(.055*j+.04*i,-.41-.05*i+.041*side,-.022)
				Art.feather(joint,p,d,.09,["7a7064","66574a","aa9780"][i])
		frames.append(bones)
	rest_pose(0.,0.)

func rest_pose(dt,speed):
	age+=dt
	var run=clampf(speed*.25,0.,1.)
	for arm in frames:
		arm[0].rotation=Vector3(0,.54+run*.26,.08+.048*sin(age*2.)+.07*run*sin(age*10.))
		arm[1].rotation=Vector3(.04,.27,-.41)
		arm[2].rotation=Vector3(.14,.28,-1.03+.09*sin(age*2.-run))

func spread(index,arm,weight):
	for j in arm.size():
		var bone=frames[index][j]
		bone.quaternion=bone.quaternion.slerp(arm[j].quaternion,weight)
