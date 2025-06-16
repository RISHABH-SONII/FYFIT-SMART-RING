package com.smartring.smartring;

import android.content.Intent;
import android.util.Log;

import com.sxr.sdk.ble.keepfit.service.BluetoothLeService;
public class SampleBleService extends BluetoothLeService {
    public static String ECG_SWITCH = "ECG_SWITCH";
    public static String ECG_VALUE = "ECG_VALUE";
    public static String FACTORYMODE_TEST_SWITCH = "FACTORYMODE_TEST_SWITCH";
    public static String FACTORYMODE_TEST_VALUE = "FACTORYMODE_TEST_VALUE";

    @Override
    public void onCreate() {
        super.onCreate();

    }

    // Optional: If you're using foreground service
    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        // Start foreground notification here if required
        return START_STICKY;
    }

}
