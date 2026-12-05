# query for statusline.cmd
# each output line is "NAME=value", and statusline.cmd sets it to the batch variable NAME
#   for /f "tokens=1* delims==" -> %%a = NAME (before first '='), %%b = value (rest of the line)
# so the order of lines doesn't matter
# "\( ... )" - string interpolation: result of ( ... ) is inserted into the string

# ESC : ESC character (ASCII 27) for ANSI color codes
"ESC=\([27] | implode)"
# MODEL : model.id - model name of AI (show 'id' rather than 'display_name')
, "MODEL=\(.model.id)"
# EFFORT : effort.level
, "EFFORT=\(.effort.level)"
# THINK : thinking
, "THINK=\(.thinking.enabled // false)"
# PROJECT : workspace.project_dir - project path
, "PROJECT=\(.workspace.project_dir)"
# CURRENT : workspace.current_dir - current path
, "CURRENT=\(.workspace.current_dir)"
# CTX : context usage, how much context memory is fulled.  if /clear, it reset.
, "CTX=\(.context_window.used_percentage // -1 | round)"
# CTX_SIZE : estimated auto-compact window ($w), reverse-calculated from used_percentage (rounded, +-0.5)
, (.context_window.total_input_tokens // 0) as $tokens 		# context size of last prompt request
| (.context_window.used_percentage // 0) as $percent		# used percentage by autocompactWindow, if autocompactwindow doesn't exist, use context_window_size
| (.context_window.context_window_size // 0) as $modelctx 	# max context size which model supports (1M)
| ( if $percent >= 1 and $tokens > 0 then  # if input token is valid,
	# percent is rounded using (+-0.5%), so the window is a range, not one value
	($tokens*100/($percent+0.5)) as $lo        # smallest possible window
	| ($tokens*100/($percent-0.5)) as $hi        # largest possible window
	| ($tokens*100/$percent)       as $guess     # most likely window
	| if $modelctx >= $lo and $modelctx <= $hi then
	$modelctx                                  # max context fits the range -> use it
	else
	first(
		(100000, 50000, 10000) as $step      # try 100K -> 50K -> 10K units
		| [ range(($lo/$step|floor); ($hi/$step|floor)+2)
		| . * $step                        # multiples of $step around the range
		| select(. >= $lo and . <= $hi and . >= 100000 and . <= $modelctx) ]
		| select(length > 0)                   # no candidate -> try next unit
		| min_by(. - $guess | if . < 0 then -. else . end)   # closest to $guess (absolute diff)
		) // -1                                  # no candidate in any unit -> -1
	end
	# if input token is invalid, doesn't show anything
	else -1 end
) as $w
| "CTX_SIZE=\(if $w > 0 then ($w / 1000 | round) else -1 end)" # auto-compact window in K units (400000 -> 400), -1 if unknown
# CTX_GUESSFLAG : 1 if context usage is below 10% -> shown with "~", else 0
# because CTX_SIZE accuracy is low under 10% used percentage
, "CTX_GUESSFLAG=\(if $w > 0 and $percent < 10 then 1 else 0 end)"
# FIVE : usage about 5 hours limit
, "FIVE=\(.rate_limits.five_hour.used_percentage // -1 | round)"
# FIVE_MIN : residue time for next 5 hours limit
, "FIVE_MIN=\(if .rate_limits.five_hour.resets_at then ((.rate_limits.five_hour.resets_at - now) / 60 | round) else -1 end)"
# SEVEN : usage about 7 days limit
, "SEVEN=\(.rate_limits.seven_day.used_percentage // -1 | round)"
# SEVEN_MIN : residue time for next 7 days limit
, "SEVEN_MIN=\(if .rate_limits.seven_day.resets_at then ((.rate_limits.seven_day.resets_at - now) / 60 | round) else -1 end)"
