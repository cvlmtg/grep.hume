;;; Loaded with a copy of the plugin whose version check asks for a HUME
;;; newer than any: the plugin must refuse to load, naming itself and the
;;; version it needs.
(load-plugin! "core:stdlib")
(load-plugin! "@PLUGIN@")
