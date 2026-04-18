@echo off
set "JAVA_HOME=C:\jdk-17.0.12+7"
set "PATH=C:\jdk-17.0.12+7\bin;C:\Program Files\Git\bin;C:\Windows\System32;%PATH%"
set "HTTP_PROXY=http://127.0.0.1:7890"
set "HTTPS_PROXY=http://127.0.0.1:7890"
set "ANDROID_HOME=C:\Users\Administrator\AppData\Local\Android\Sdk"
set "ANDROID_SDK_ROOT=C:\Users\Administrator\AppData\Local\Android\Sdk"
"C:\gradle-8.14\bin\gradle.bat" %*
