package com.yourcompany;

import android.content.Context;

public class QtBridge {
    private static Context appContext;

    public static void setAppContext(Context ctx) {
        appContext = ctx;
    }

    public static Context getAppContext() {
        return appContext;
    }

    // Java → C++ 状态回调
    public static native void playerStatusChanged(String status);
}
