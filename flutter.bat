@echo off
set "PATH=C:\gradle-8.14\bin;C:\Program Files\Git\bin;%PATH%"
set "HTTP_PROXY=http://127.0.0.1:7890"
set "HTTPS_PROXY=http://127.0.0.1:7890"
set "ANDROID_HOME=C:\Users\Administrator\AppData\Local\Android\Sdk"
set "ANDROID_SDK_ROOT=C:\Users\Administrator\AppData\Local\Android\Sdk"
set "JAVA_HOME=C:\Program Files\Huawei\DevEco Studio\jbr"
call "%LOCALAPPDATA%\flutter\bin\flutter.bat" %*
