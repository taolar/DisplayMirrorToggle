on run
    set helperPath to (POSIX path of (path to me)) & "Contents/Resources/DisplayMirrorToggle"
    try
        set resultMessage to do shell script quoted form of helperPath
        display notification resultMessage with title "屏幕镜像开关"
    on error errorMessage number errorNumber
        if errorNumber is not -128 then
            display dialog errorMessage with title "屏幕镜像开关" buttons {"好"} default button "好" with icon stop
        end if
    end try
end run
