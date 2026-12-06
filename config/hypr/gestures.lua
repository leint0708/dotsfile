------------------
---- GESTURES ----
------------------

-- See https://wiki.hypr.land/configuring/core/gestures/
hl.config({
    gestures = {
        workspace_swipe_distance     = 300,
        workspace_swipe_cancel_ratio = 0.3,
        workspace_swipe_create_new   = true,
        workspace_swipe_forever      = false,
    },
})

hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})
