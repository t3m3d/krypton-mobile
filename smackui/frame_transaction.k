// A sealed render queue is valid for one live surface generation only.
module mobile_frame_transaction
func frameBegin(life, capacity, frameId) {
 if lifecycleCanRender(life) == 0 || frameId < 1 || frameId > 1000000000 { emit "" }
 let queueBox = renderQueueNew(capacity)
 if queueBox == "" { emit "" }
 let f = structNew()
 f = setField(f, "generation", getField(life, "generation"))
 f = setField(f, "activation", getField(life, "activation"))
 f = setField(f, "id", frameId)
 emit setField(f, "queue", queueBox)
}
func frameAdd(f, command) {
 if f == "" { emit "" }
 emit setField(f, "queue", renderPush(getField(f, "queue"), command))
}
func frameSeal(f) {
 if f == "" { emit "" }
 emit setField(f, "queue", renderSeal(getField(f, "queue")))
}
func frameCanSubmit(f, life, lastSubmitted) {
 if f == "" || getField(f, "id") <= lastSubmitted { emit 0 }
 if getField(f, "activation") != getField(life, "activation") { emit 0 }
 if lifecycleFrameAllowed(life, getField(f, "generation")) == 0 { emit 0 }
 emit renderReady(getField(f, "queue"))
}
