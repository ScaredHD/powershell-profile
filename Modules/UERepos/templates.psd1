@{
    editor   = @{ Base = 'engine'; Path = 'Engine\Binaries\Win64\UnrealEditor.exe' }
    build    = @{ Base = 'engine'; Path = 'Engine\Build\BatchFiles\Build.bat' }
    sln      = @{ Base = 'engine'; Path = 'UE5.sln' }
    content  = @{ Base = 'game';   Path = 'Content' }
    uproject = @{ Base = 'game';   Path = '*.uproject' }
    saved    = @{ Base = 'game';   Path = 'Saved' }
    batch    = @{ Base = 'engine'; Path = 'Engine\Build\BatchFiles' }
}
