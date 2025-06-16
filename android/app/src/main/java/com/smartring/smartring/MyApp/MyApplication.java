package com.smartring.smartring.MyApp;


import android.app.Application;
import android.content.Context;


public class MyApplication extends Application {

    public static Context context;
    @Override
    public void onCreate() {
        super.onCreate();
        context = this;

//        bleConnectionService = new BLEConnectionService(this);

        // Start BLEConnectionService the proper way

    }


    public static Context getContext() {
        return context;
    }

}
