# 当前 release 未开启混淆（minifyEnabled false）。
# 若日后开启，需保留 JS 桥方法名：
# -keepclassmembers class com.dawang.weighttracker.MainActivity$JsBridge { public void saveFile(...); }
# -keepclassmembers class * { @android.webkit.JavascriptInterface <methods>; }
