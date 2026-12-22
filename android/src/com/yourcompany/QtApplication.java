package com.yourcompany;

import android.content.Context;

// 注意：不 import org.qtproject...QtApplication，
// 用全限定名继承，避免类名冲突编译错误
public class QtApplication
        extends org.qtproject.qt.android.bindings.QtApplication {

    @Override
    public void onCreate() {
        super.onCreate();
        Context appCtx = getApplicationContext();
        QtBridge.setAppContext(appCtx);
        android.util.Log.i("QtPlayer", "QtApplication.onCreate: context injected = "
                + (appCtx != null));
    }
}
