package com.smartring.smartring;


import android.Manifest;
import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.content.BroadcastReceiver;
import android.content.ComponentName;
import android.content.Context;
import android.content.DialogInterface;
import android.content.Intent;
import android.content.IntentFilter;
import android.content.ServiceConnection;
import android.content.SharedPreferences;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.IBinder;
import android.os.Looper;
import android.os.Message;
import android.os.RemoteException;
import android.provider.Settings;
import android.util.Log;
import android.widget.PopupWindow;
import android.widget.Toast;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.annotation.RequiresApi;
import androidx.core.content.ContextCompat;

import com.smartring.smartring.MyApp.MyApplication;
import com.smartring.smartring.ecg.ShareUtil;
import com.sxr.sdk.ble.keepfit.aidl.BleClientOption;
import com.sxr.sdk.ble.keepfit.aidl.ContactInfo;
import com.sxr.sdk.ble.keepfit.aidl.ECardInfo;
import com.sxr.sdk.ble.keepfit.aidl.ECardInfoItem;
import com.sxr.sdk.ble.keepfit.aidl.IRemoteService;
import com.sxr.sdk.ble.keepfit.aidl.IServiceCallback;
import com.sxr.sdk.ble.keepfit.aidl.SmsRspInfo;
import com.sxr.sdk.ble.keepfit.aidl.SmsRspInfoItem;

import net.grandcentrix.tray.AppPreferences;

import java.io.File;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Date;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.Timer;
import java.util.TimerTask;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.MethodChannel.Result;
import io.flutter.plugin.common.MethodCall;


public class MainActivity extends FlutterActivity {
    private static final String CHANNEL = "com.smartring.smartring/ble";
    private final Handler handler = new Handler(Looper.getMainLooper());
    Handler mainHandler = new Handler(Looper.getMainLooper());

    MethodChannel channel;
    private static final String TAG = "MainActivity";
    private BluetoothAdapter bluetoothAdapter;
    private MethodChannel.Result scanResult;
    private BroadcastReceiver receiver;
    public SharedPreferences sharedPreferences;
    private int sleepcount = 0;
    private boolean bStart = false;
    private PopupWindow window;
    public static IRemoteService mService;
    private boolean bSaveLog = true;
    public static String macid;
    private int deviceColorType = 0;
    private int deviceShapeType = 0;
    private int deviceWatchWidth = 0;
    private int deviceWatchHeight = 0;
    private int deviceWatchUnitWidth = 0;
    private int deviceWatchReviewWidth = 0;
    private int deviceWatchReviewHeight = 0;
    private String mClassicBtDeviceBtName = "";


    @RequiresApi(api = Build.VERSION_CODES.TIRAMISU)
    @Override
    protected void onCreate(@Nullable Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        ShareUtil.init(this);
        channel = new MethodChannel(getFlutterEngine().getDartExecutor().getBinaryMessenger(), CHANNEL);
        sharedPreferences = getSharedPreferences("data",Context.MODE_PRIVATE);

        Intent serviceIntent = new Intent(this, SampleBleService.class);
        bindService(serviceIntent, mServiceConnection, 1);
        IntentFilter intentFilter = new IntentFilter();
        intentFilter.addAction(SampleBleService.ECG_SWITCH);
        intentFilter.addAction(SampleBleService.FACTORYMODE_TEST_SWITCH);
        intentFilter.addAction(CommonAttributes.ACTION_NOTIFY_CLASSIC_BT_NEED_CONNECT);
        intentFilter.addAction(CommonAttributes.ACTION_NOTIFY_CLASSIC_BT_RETRY_BOND);
        intentFilter.addAction(CommonAttributes.ACTION_NOTIFY_CLASSIC_BT_CREATE_BOND);
        intentFilter.addAction(CommonAttributes.ACTION_REQUEST_DIAL_JSON_CONTENT);
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                registerReceiver(broadcastReceiver, intentFilter, Context.RECEIVER_EXPORTED);
            } else {
                registerReceiver(broadcastReceiver, intentFilter);
            }
            Log.d("AMAN", "BroadcastReceiver registered successfully");
        } catch (Exception e) {
            Log.e("AMAN", "BroadcastReceiver registration failed", e);
            Toast.makeText(this, "Receiver registration failed: " + e.getMessage(), Toast.LENGTH_LONG).show();
        }


    }

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), CHANNEL)
                .setMethodCallHandler(this::handleMethodCall);
    }

    private void handleMethodCall(MethodCall call, Result result) {
        switch (call.method) {
            case "initBLE":
                initBLE(result);
                break;
            case "heartRateMode":
                callRemoteSetHeartRateMode();
                break;
            case "disconnectBt":
                disconnectBt();
                break;
            case "stopScan":
                stopScan(result);
                break;
            case "connect":
                connect(call, result);
                break;
            case "disconnect":
                disconnect(result);
                break;
            case "getBatteryLevel":
                getBatteryLevel(result);
                break;
            case "setDeviceTime":
                setDeviceTime(result);
                break;
            case "getCurrentSportData":
                getCurrentSportData(result);
                break;
            case "setAlarm":
                setAlarm(call, result);
                break;
            case "setUserInfo":
                setUserInfo(call, result);
                break;
            case "setParameters":
                setParameters(call, result);
                break;
            case "getDeviceInfo":
                getDeviceInfo(result);
                break;
            default:
                result.notImplemented();
                break;
        }
    }

    private void initBLE(Result result) {
        try {
            bluetoothAdapter = BluetoothAdapter.getDefaultAdapter();
            if (bluetoothAdapter == null) {
                result.error("BLUETOOTH_NOT_AVAILABLE", "Bluetooth is not available on this device", null);
                return;
            }
            result.success(null);
        } catch (Exception e) {
            result.error("INIT_ERROR", e.getMessage(), null);
        }
    }


    private void stopScan(Result result) {

    }

    private void connect(MethodCall call, Result result) {
        try {
//            Intent intent = new Intent(this, MainDemoActivity.class);
//            startActivity(intent);
            String deviceName = call.argument("deviceName");
            String macAddress = call.argument("macAddress");

            Log.d("SELECTED_DEVICE", deviceName + " : " + macAddress);
            callRemoteConnect(deviceName, macAddress);
            result.success(true);
        } catch (Exception e) {
            result.error("CONNECT_ERROR", e.getMessage(), null);
        }
    }

    private void disconnect(Result result) {
        try {
            // Implement disconnection logic here
            result.success(null);
        } catch (Exception e) {
            result.error("DISCONNECT_ERROR", e.getMessage(), null);
        }
    }

    private void getBatteryLevel(Result result) {
        try {
            // Implement battery level retrieval logic here
            result.success(100); // Placeholder value
        } catch (Exception e) {
            result.error("BATTERY_ERROR", e.getMessage(), null);
        }
    }

    private void setDeviceTime(Result result) {
        try {
            // Implement device time setting logic here
            result.success(null);
        } catch (Exception e) {
            result.error("TIME_ERROR", e.getMessage(), null);
        }
    }

    private void getCurrentSportData(Result result) {
        try {
            // Implement sport data retrieval logic here
            result.success(null);
        } catch (Exception e) {
            result.error("SPORT_DATA_ERROR", e.getMessage(), null);
        }
    }

    private void setAlarm(MethodCall call, Result result) {
        try {
            // Implement alarm setting logic here
            result.success(null);
        } catch (Exception e) {
            result.error("ALARM_ERROR", e.getMessage(), null);
        }
    }

    private void setUserInfo(MethodCall call, Result result) {
        try {
            // Implement user info setting logic here
            result.success(null);
        } catch (Exception e) {
            result.error("USER_INFO_ERROR", e.getMessage(), null);
        }
    }

    private void setParameters(MethodCall call, Result result) {
        try {
            // Implement parameters setting logic here
            result.success(null);
        } catch (Exception e) {
            result.error("PARAMETERS_ERROR", e.getMessage(), null);
        }
    }

    private void getDeviceInfo(Result result) {
        try {
            // Implement device info retrieval logic here
            result.success(null);
        } catch (Exception e) {
            result.error("DEVICE_INFO_ERROR", e.getMessage(), null);
        }
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();
        if (receiver != null) {
            unregisterReceiver(receiver);
            receiver = null;
        }
    }


    //------------------------------------------------------------------------------------TODO

    private ServiceConnection mServiceConnection = new ServiceConnection() {
        @Override
        public void onServiceConnected(ComponentName name, IBinder service) {
            try {
                //Toast.makeText(MyApplication.getContext(), "Service connected", Toast.LENGTH_SHORT).show();
                mService = IRemoteService.Stub.asInterface(service);

                mService.registerCallback(mServiceCallback);
                mService.openSDKLog(bSaveLog, CommonAttributes.P_LOG_PATH, "demo.log");

                boolean isConnected = callRemoteIsConnected();

                if (isConnected == false) {

                    Log.d("ServiceConnection", "Disconnected");

                } else {
                    int authrize = callRemoteIsAuthrize();
                    if (authrize == 200) {
                        macid = callRemoteGetConnectedDevice();
                        Log.d("ServiceConnection", "Connected");

                    }
                }

            } catch (RemoteException e) {
                Log.d("RemoteException", e + "");

                e.printStackTrace();
            }
        }

        @Override
        public void onServiceDisconnected(ComponentName name) {
            Toast.makeText(MyApplication.getContext(), "Service disconnected", Toast.LENGTH_SHORT).show();
            mService = null;
        }
    };

//    private IServiceCallback mServiceCallback = new IServiceCallback.Stub() {
//        @Override
//        public void onConnectStateChanged(int state) throws RemoteException {
//            Log.d("BLE", "onConnectStateChanged: state = " + state);
//            updateConnectState(state);
//
//            if (state == 2) { // Connected
//                showToast("BLE", "Device connected");
//                channel.invokeMethod("connectionResult", "Device Connected");
//
//                // ✅ Authorize SDK if required (only if your SDK supports it)
//                try {
//                    int authCode = callRemoteIsAuthrize();
//                    Log.d("BLE", "Authorization check: " + authCode);
//                    if (authCode != 200) {
//                        // You might need to call the correct method from SDK here
//                        // Example: mService.authSdk(); or mService.setBindedInfo(...)
//                        mService.setBindedInfo(CommonAttributes.BOND_ACTION_APP_START, CommonAttributes.BOND_STATE_NO, CommonAttributes.OS_TYPE);
//                        Log.d("BLE", "Requested SDK authorization");
//                    }
//                } catch (Exception e) {
//                    Log.e("BLE", "Auth error: " + e.getMessage());
//                }
//
//                // ✅ Set device time (if required by device)
//                try {
//                    mService.setDeviceTime();
//                } catch (Exception e) {
//                    Log.e("BLE", "Failed to set time: " + e.getMessage());
//                }
//
//                // ✅ Optional: Set user info
//                try {
//                    // Replace with real user data if needed
//                    mService.setUserInfo(); // age, height, weight, gender
//                } catch (Exception e) {
//                    Log.e("BLE", "Failed to set user info: " + e.getMessage());
//                }
//
//            } else if (state == 0) {
//                channel.invokeMethod("connectionResult", "Device Disconnected");
//
//                showToast("BLE", "Device disconnected");
//                Log.d("BLE", "Device disconnected");
//            } else {
//                channel.invokeMethod("connectionResult", "Unhandled connect state: " + state);
//
//                Log.d("BLE", "Unhandled connect state: " + state);
//            }
//        }
//
//
//        @Override
//        public void onScanCallback(final String deviceName, final String deviceMacAddress, final int rssi, String ver, String cid, String did, String bindFlag, String bindState)
//                throws RemoteException {
//            saveLog(String.format("onScanCallback <%1$s>[%2$s](%3$d)", deviceName, deviceMacAddress, rssi));
//
//        }
//
//
//        @Override
//        public void onSetNotify(int result) throws RemoteException {
//            showToast("onSetNotify", String.valueOf(result));
//        }
//
//        @Override
//        public void onSetUserInfo(int result) throws RemoteException {
//            showToast("onSetUserInfo", "" + result);
//        }
//
//        @Override
//        public void onAuthSdkResult(int errorCode) throws RemoteException {
//            showToast("onAuthSdkResult", errorCode + "");
//        }
//
//        @Override
//        public void onGetDeviceTime(int result, String time) throws RemoteException {
//            showToast("onGetDeviceTime", String.valueOf(time));
//        }
//
//        @Override
//        public void onSetDeviceTime(int arg0) throws RemoteException {
//            showToast("onSetDeviceTime", arg0 + "");
//        }
//
//        @Override
//        public void onSetDeviceInfo(int arg0) throws RemoteException {
//            showToast("onSetDeviceInfo", arg0 + "");
//        }
//
//
//        @Override
//        public void onAuthDeviceResult(int arg0) throws RemoteException {
//            showToast("onAuthDeviceResult", arg0 + "");
//        }
//
//
//        @Override
//        public void onSetAlarm(int arg0) throws RemoteException {
//            showToast("onSetAlarm", arg0 + "");
//        }
//
//        @Override
//        public void onSendVibrationSignal(int arg0) throws RemoteException {
//            showToast("onSendVibrationSignal", "result:" + arg0);
//        }
//
//        @Override
//        public void onGetDeviceBatery(int arg0, int arg1) throws RemoteException {
//            new Handler(Looper.getMainLooper()).post(() -> {
//                channel.invokeMethod("batery", arg0 + "");
//            });
//            showToast("onGetDeviceBatery", "batery:" + arg0 + ", statu " + arg1);
//        }
//
//
//        @Override
//        public void onSetDeviceMode(int arg0) throws RemoteException {
//            showToast("onSetDeviceMode", "result:" + arg0);
//        }
//
//        @Override
//        public void onSetHourFormat(int arg0) throws RemoteException {
//            showToast("onSetHourFormat ", "result:" + arg0);
//
//        }
//
//        @Override
//        public void setAutoHeartMode(int arg0) throws RemoteException {
//            showToast("setAutoHeartMode ", "result:" + arg0);
//        }
//
//
//        @Override
//        public void onGetCurSportData(int type, long timestamp, int step, int distance,
//                                      int cal, int cursleeptime, int totalrunningtime, int steptime) throws RemoteException {
//            Date date = new Date(timestamp * 1000);
//            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.getDefault());
//            String time = sdf.format(date);
//
//            if (type == 0) {
//                if (timestamp != 0) {
//                    mainHandler.post(() -> channel.invokeMethod("timestamp", String.valueOf(timestamp)));
//                }
//                if (step != 0) {
//                    mainHandler.post(() -> channel.invokeMethod("step", String.valueOf(step)));
//                }
//                if (distance != 0) {
//                    mainHandler.post(() -> channel.invokeMethod("distance", String.valueOf(distance)));
//                }
//                if (cal != 0) {
//                    mainHandler.post(() -> channel.invokeMethod("cal", String.valueOf(cal)));
//                }
//                if (cursleeptime != 0) {
//                    mainHandler.post(() -> channel.invokeMethod("cursleeptime", String.valueOf(cursleeptime)));
//                }
//
//                if (steptime != 0) {
//                    mainHandler.post(() -> channel.invokeMethod("steptime", String.valueOf(steptime)));
//                }
//            } else if (type == 1) {
//                if (totalrunningtime != 0) {
//                    mainHandler.post(() -> channel.invokeMethod("totalrunningtime", String.valueOf(totalrunningtime)));
//                }
//            }
//
//            // Optional: for logging/debugging only
//            showToast("onGetCurSportData", "type : " + type + " , time :" + time + " , step: " + step + ", distance :" + distance + ", cal :" + cal + ", cursleeptime :" + cursleeptime + ", totalrunningtime:" + totalrunningtime);
//        }
//
//
//        @Override
//        public void onGetSenserData(int result, long timestamp, int heartrate, int sleepstatu)
//                throws RemoteException {
//            Date date = new Date(timestamp * 1000);
//            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.getDefault());
//            String time = sdf.format(date);
//            if(result==1){
//                if(heartrate !=0){
//                    mainHandler.post(() -> channel.invokeMethod("heartRate", String.valueOf(heartrate)));
//
//                }
//            }
//            showToast("onGetSenserData", "result: " + result + ",time:" + time + ",heartrate:" + heartrate + ",sleepstatu:" + sleepstatu);
//
//        }
//
//
//        @Override
//        public void onGetDataByDay(int type, long timestamp, int step, int heartrate) throws RemoteException {
//            Date date = new Date(timestamp * 1000);
//            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.getDefault());
//            String recorddate = sdf.format(date);
//
//            showToast("onGetDataByDay", "type:" + type + ",time::" + recorddate + ",step:" + step + ",heartrate:" + heartrate);
//            if (type == 2) {
//                sleepcount++;
//            }
//        }
//
//        @Override
//        public void onGetDataByDayEnd(int type, long timestamp) throws RemoteException {
//            Date date = new Date(timestamp * 1000);
//            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.getDefault());
//            String recorddate = sdf.format(date);
//            showToast("onGetDataByDayEnd", type + " time:" + recorddate + ",sleepcount:" + sleepcount);
//            sleepcount = 0;
//        }
//
//
//        @Override
//        public void onSetPhontMode(int arg0) throws RemoteException {
//            showToast("onSetPhontMode", "result:" + arg0);
//        }
//
//
//        @Override
//        public void onSetSleepTime(int arg0) throws RemoteException {
//            showToast("onSetSleepTime", "result:" + arg0);
//        }
//
//
//        @Override
//        public void onSetIdleTime(int arg0) throws RemoteException {
//            showToast("onSetIdleTime", "result:" + arg0);
//        }
//
//
//        @Override
//        public void onGetDeviceInfo(int version, String macaddress, String vendorCode,
//                                    String productCode, int result) throws RemoteException {
//            showToast("onGetDeviceInfo", "version :" + version + ",macaddress : " + macaddress + ",vendorCode : " + vendorCode + ",productCode :" + productCode + " , CRCresult :" + result);
//            String fwVer = vendorCode + productCode + "V" + version;
//            sharedPreferences.put(CommonAttributes.FIRMWARE_VERSION + "-" + macid, fwVer);
//        }
//
//        @Override
//        public void onGetDeviceAction(int type) throws RemoteException {
//            showToast("onGetDeviceAction", "type:" + type);
//            if (type == 5) {
//
//            }
//        }
//
//
//        @Override
//        public void onGetBandFunction(int result, boolean[] results) throws RemoteException {
//            showToast("onGetBandFunction", "result : " + result + ", results :" + results.length);
//
//            String function = "";
//            for (int i = 0; i < results.length; i++) {
//                function += String.valueOf((i + 1) + "=" + results[i] + " ");
//            }
//            showToast("onGetBandFunction", function);
//        }
//
//        @Override
//        public void onSetLanguage(int arg0) throws RemoteException {
//            showToast("onSetLanguage", "result:" + arg0);
//
//        }
//
//
//        @Override
//        public void onSendWeather(int arg0) throws RemoteException {
//            showToast("onSendWeather", "result:" + arg0);
//        }
//
//
//        @Override
//        public void onSetAntiLost(int arg0) throws RemoteException {
//            showToast("onSetAntiLost", "result:" + arg0);
//
//        }
//
//
//        @Override
//        public void onReceiveSensorData(int arg0, int arg1, int arg2, int arg3,
//                                        int arg4) throws RemoteException {
//            showToast("onReceiveSensorData", "result:" + arg0 + " , " + arg1 + " , " + arg2 + " , " + arg3 + " , " + arg4);
//        }
//
//
//        @Override
//        public void onSetBloodPressureMode(int arg0) throws RemoteException {
//            showToast("onSetBloodPressureMode", "result:" + arg0);
//        }
//
//
//        @Override
//        public void onGetMultipleSportData(int flag, String recorddate, int mode, int value)
//                throws RemoteException {
////            Date date = new Date(timestamp * 1000);
////            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.getDefault());
////            String recorddate = sdf.format(date);
//            showToast("onGetMultipleSportData", "flag:" + flag + " , mode :" + mode + " recorddate:" + recorddate + " , value :" + value);
//        }
//
//
//        @Override
//        public void onSetGoalStep(int result) throws RemoteException {
//            showToast("onSetGoalStep", "result:" + result);
//        }
//
//
//        @Override
//        public void onSetDeviceHeartRateArea(int result) throws RemoteException {
//            showToast("onSetDeviceHeartRateArea", "result:" + result);
//        }
//
//
//        @Override
//        public void onSensorStateChange(int type, int state)
//                throws RemoteException {
//
//            showToast("onSensorStateChange", "type:" + type + " , state : " + state);
//        }
//
//        @Override
//        public void onReadCurrentSportData(int mode, String time, int step,
//                                           int cal) throws RemoteException {
//
//            showToast("onReadCurrentSportData", "mode:" + mode + " , time : " + time + " , step : " + step + " cal :" + cal);
//        }
//
//        @Override
//        public void onGetOtaInfo(boolean isUpdate, String version, String path) throws RemoteException {
//            showToast("onGetOtaInfo", "isUpdate " + isUpdate + " version " + version + " path " + path);
//        }
//
//        @Override
//        public void onGetOtaUpdate(int step, int progress) throws RemoteException {
//            showToast("onGetOtaUpdate", "step " + step + " progress " + progress);
//        }
//
//        @Override
//        public void onSetDeviceCode(int result) throws RemoteException {
//            showToast("onSetDeviceCode", "result " + result);
//        }
//
//        @Override
//        public void onGetDeviceCode(byte[] bytes) throws RemoteException {
//            showToast("onGetDeviceCode", "bytes " + SysUtils.printHexString(bytes));
//        }
//
//        @Override
//        public void onCharacteristicChanged(String uuid, byte[] bytes) throws RemoteException {
//            showToast("onCharacteristicChanged", uuid + " " + SysUtils.printHexString(bytes));
//        }
//
//        @Override
//        public void onCharacteristicWrite(String uuid, byte[] bytes, int status) throws RemoteException {
//            showToast("onCharacteristicWrite", status + " " + uuid + " " + SysUtils.printHexString(bytes));
//        }
//
//        @Override
//        public void onSetEcgMode(int result, int state) throws RemoteException {
//            showToast("onSetEcgMode", "result " + result + " state " + state);
//        }
//
//        @Override
//        public void onGetEcgValue(int state, int[] values) throws RemoteException {
//            showToast("onGetEcgValue", "state " + state + " value " + values.length);
//            Intent intent = new Intent(SampleBleService.ECG_VALUE);
//            intent.putExtra("values", values);
//            MyApplication.getContext().sendBroadcast(intent);
//        }
//
//        @Override
//        public void onGetEcgHistory(long timestamp, int number) throws RemoteException {
//            showToast("onGetEcgHistory", "timestamp " + timestamp + " number " + number);
//
//        }
//
//        @Override
//        public void onGetEcgStartEnd(int id, int state, long timestamp) throws RemoteException {
//            showToast("onGetEcgStartEnd", "id " + id + " state " + state + " timestamp " + timestamp);
//
//        }
//
//        @Override
//        public void onGetEcgHistoryData(int id, int[] values) throws RemoteException {
//            showToast("onGetEcgHistoryData", "id " + id + " values " + values.length);
//
//        }
//
//        @Override
//        public void onSetDeviceName(int result) throws RemoteException {
//            showToast("onSetDeviceName", "result " + result);
//        }
//
//        @Override
//        public void onGetDeviceRssi(int rssi) throws RemoteException {
//            showToast("onGetDeviceRssi", "rssi " + rssi);
//        }
//
//        @Override
//        public void onSetReminder(int result) throws RemoteException {
//            showToast("onSetReminder", "result " + result);
//
//        }
//
//        @Override
//        public void onSetReminderText(int result) throws RemoteException {
//            showToast("onSetReminderText", "result " + result);
//
//        }
//
//        @Override
//        public void onSetBPAdjust(int result) throws RemoteException {
//            showToast("onSetBPAdjust", "result " + result);
//
//        }
//
//        @Override
//        public void onSetTemperatureMode(int result) throws RemoteException {
//            showToast("onSetTemperatureMode", "result " + result);
//
//        }
//
//        @Override
//        public void onGetTemperatureData(int surfaceTemp, int bodyTemp) throws RemoteException {
//            showToast("onGetTemperatureData", "surfaceTemp " + surfaceTemp + ", bodyTemp" + bodyTemp);
//
//        }
//
//        @Override
//        public void onTemperatureModeChange(int enable) throws RemoteException {
//            showToast("onTemperatureModeChange", "enable " + enable);
//        }
//
//        @Override
//        public void onGetDeviceDial(String productType, String productId, int watchWidth, int watchHeight, int unitWidth, int colorMode, int isCustom, int dialId, int reviewWatchWidth, int reviewWatchHeight, int shapeType) throws RemoteException {
//            showToast("onGetDeviceDial", productType + "," + productId + "," + watchWidth + "," + watchHeight + "," + unitWidth + "," + colorMode + "," + isCustom + "," + reviewWatchWidth + "," + reviewWatchHeight + "," + shapeType);
//            sharedPreferences.put(CommonAttributes.FUNCTION_DIAL_PRODUCTTYPE + "-" + macid, productType);
//            sharedPreferences.put(CommonAttributes.FUNCTION_DIAL_PRODUCTID + "-" + macid, productId);
//            sharedPreferences.put(CommonAttributes.FUNCTION_DIAL_ID + "-" + macid, String.valueOf(dialId));
//            deviceColorType = colorMode;
//            deviceShapeType = shapeType;
//            deviceWatchWidth = watchWidth;
//            deviceWatchHeight = watchHeight;
//            deviceWatchUnitWidth = unitWidth;
//            deviceWatchReviewWidth = reviewWatchWidth;
//            deviceWatchReviewHeight = reviewWatchHeight;
//        }
//
//        @Override
//        public void onSetDeviceDialState() throws RemoteException {
//            showToast("onSetDeviceDialState", "");
//        }
//
//        @Override
//        public void onSetDeviceWallpaperState() throws RemoteException {
//            showToast("onSetDeviceWallpaperState", "");
//        }
//
//        @Override
//        public void onEditDeviceDialCustom() throws RemoteException {
//            showToast("onEditDeviceDialCustom", "");
//        }
//
//        @Override
//        public void onGetDeviceDialCustom(int timePos, int timeAboveContent, int timeBelowContent, int fontColorType) throws RemoteException {
//            showToast("onGetDeviceDialCustom", timePos + "," + timeAboveContent + "," + timeBelowContent + "," + fontColorType);
//        }
//
//        @Override
//        public void onSetFemaleReminder() throws RemoteException {
//            showToast("onSetFemaleReminder", "");
//        }
//
//        @Override
//        public void onNotifyClassicBtName(String deviceBtName) throws RemoteException {
//            showToast("onNotifyClassicBtName", deviceBtName);
//            mClassicBtDeviceBtName = deviceBtName;
//        }
//
//        @Override
//        public void onNotifyClassicBtInfo(int btState, int pareState, String deviceMac, String phoneMac) throws RemoteException {
//            showToast("onNotifyClassicBtInfo", btState + "," + pareState + "," + deviceMac + "," + phoneMac);
//            mClassicBtDeviceBtName = "";
//            if (btState == 1) {
//
//                boolean bBonded = false;
//                BluetoothAdapter adapter = BluetoothAdapter.getDefaultAdapter();
//                Set<BluetoothDevice> devices = adapter.getBondedDevices();
//                if (devices.size() > 0) {
//                    for (Iterator iterator = devices.iterator(); iterator.hasNext(); ) {
//                        BluetoothDevice bluetoothDevice = (BluetoothDevice) iterator.next();
//                        //得到远程已配对蓝牙设备的mac地址
//                        saveLog("onNotifyClassicBtInfo : " + bluetoothDevice.getAddress() + " type: " + bluetoothDevice.getType());
//                        if (bluetoothDevice.getAddress().equalsIgnoreCase(deviceMac)) {
//                            bBonded = true;
//                            saveLog("device bonded already");
//                        }
//                    }
//                }
//
//                if (pareState != 1) {
//                    String regex = "(.{2})";
//                    deviceMac = deviceMac.replaceAll(regex, "$1:");
//                    deviceMac = deviceMac.substring(0, deviceMac.length() - 1);
//                    saveLog("device mac: " + deviceMac);
//                    BluetoothDevice bd = BluetoothAdapter.getDefaultAdapter().getRemoteDevice(deviceMac);
//
//                    Intent intent = new Intent(CommonAttributes.ACTION_NOTIFY_CLASSIC_BT_CREATE_BOND);
//                    intent.putExtra("device", bd);
//                    sendBroadcastWithPackage(intent);
//                }
//            }
//        }
//
//        @Override
//        public void onNotifyContactCrc(String contactCrc) throws RemoteException {
//            showToast("onNotifyContactCrc", contactCrc);
//        }
//
//        @Override
//        public void onNotifyAppId(String appId) throws RemoteException {
//            showToast("onNotifyAppId", appId);
//        }
//
//        @Override
//        public void onGetPhoneVolume() throws RemoteException {
//            showToast("onGetPhoneVolume", "");
//        }
//
//        @Override
//        public void onNotifyBindedInfo(int action, int state) throws RemoteException {
//            showToast("onNotifyBindedInfo", String.valueOf(action) + ", " + String.valueOf(state));
//
//            switch (action) {
//                case CommonAttributes.BOND_ACTION_INIT:
//                    if (state == CommonAttributes.BOND_STATE_NO) {
//                        try {
//                            mService.setBindedInfo(CommonAttributes.BOND_ACTION_APP_START, CommonAttributes.BOND_STATE_NO, CommonAttributes.OS_TYPE);
//                        } catch (RemoteException e) {
//                            e.printStackTrace();
//                        }
//                    } else if (state == CommonAttributes.BOND_STATE_YES) {
//                    }
//                    break;
//                case CommonAttributes.BOND_ACTION_ACK:
//                    try {
//                        mService.setBindedInfo(CommonAttributes.BOND_ACTION_SUCCESS, CommonAttributes.BOND_STATE_NO, CommonAttributes.OS_TYPE);
//                    } catch (RemoteException e) {
//                        e.printStackTrace();
//                    }
//                    break;
//                case CommonAttributes.BOND_ACTION_ACK_CANCEL:
//                    saveLog("onNotifyBindedInfo : disconnect device");
//                    // update sync state
//
//                    Intent intent = new Intent(CommonAttributes.ACTION_NOTIFY_UNBOND_ACK);
//                    sendBroadcastWithPackage(intent);
//                    break;
//                case CommonAttributes.BOND_ACTION_SUCCESS:
//                    saveLog("onNotifyBindedInfo : bonded confirm");
//                    break;
//                case CommonAttributes.BOND_ACTION_UNBOND_ACK:
//                    saveLog("onNotifyBindedInfo : unbond device ack");
//                    // update sync state
//
//                    intent = new Intent(CommonAttributes.ACTION_NOTIFY_UNBOND_ACK);
//                    sendBroadcastWithPackage(intent);
//                    break;
//                default:
//                    break;
//            }
//        }
//
//        @Override
//        public void onGetDeviceState(boolean bHandOfflight, boolean bVibrate, boolean bNoDisturb) throws RemoteException {
//            showToast("onGetDeviceState", String.valueOf(bHandOfflight) + ", " + String.valueOf(bVibrate) + ", " + String.valueOf(bNoDisturb));
//        }
//
//        @Override
//        public void onNotifyECardNeedUpdate(byte[] bytes) throws RemoteException {
//            ArrayList<ECardInfoItem> alItem = new ArrayList<>();
//            ECardInfoItem item = new ECardInfoItem();
//            item.setEcardId(1);
//            item.setName("111");
//            item.setContent("111...");
//            alItem.add(item);
//
//
//            ECardInfo info = new ECardInfo(alItem);
//            mService.setECardInfoContent(info);
//        }
//
//        @Override
//        public void onNotifySmsRspNeedUpdate(byte[] bytes) throws RemoteException {
//            ArrayList<SmsRspInfoItem> alItem = new ArrayList<>();
//            SmsRspInfoItem item = new SmsRspInfoItem();
//            item.setSmsRspId(1);
//            item.setContent("111");
//            alItem.add(item);
//
//            item = new SmsRspInfoItem();
//            item.setSmsRspId(2);
//            item.setContent("222");
//            alItem.add(item);
//            item = new SmsRspInfoItem();
//            item.setSmsRspId(3);
//            item.setContent("333");
//            alItem.add(item);
//
//            SmsRspInfo info = new SmsRspInfo(alItem);
//            mService.setSmsRspInfoContent(info);
//        }
//
//        @Override
//        public void onNotifySmsRspSend(int id, String phoneNum) throws RemoteException {
//            //TODO
//            saveLog("onNotifySmsRspSend id = " + id + ", phoneNum = " + phoneNum);
//        }
//
//        @Override
//        public void onGetChatgptAction(int type) throws RemoteException {
//            //TODO
//            saveLog("onGetChatgptAction type = " + type);
//        }
//
//        @Override
//        public void onGetFactoryTestData(byte[] bytes) throws RemoteException {
//            saveLog("onGetFactoryTestData data = " + bytes.toString());
//            Intent intent = new Intent(SampleBleService.FACTORYMODE_TEST_VALUE);
//            intent.putExtra("values", bytes);
//            MyApplication.getContext().sendBroadcast(intent);
//        }
//
//        @Override
//        public void onNotifyDialJsonContent(String content) throws RemoteException {
//            saveLog("onNotifyDialJsonContent content = " + content);
//            Intent intent = new Intent(CommonAttributes.ACTION_NOTIFY_DIAL_JSON_CONTENT);
//            intent.putExtra("content", content);
//            MyApplication.getContext().sendBroadcast(intent);
//        }
//
//        @Override
//        public void onGetSportSteps(int steps) throws RemoteException {
//
//        }
//
//    };



    private IServiceCallback mServiceCallback = new IServiceCallback.Stub() {
        @Override
        public void onConnectStateChanged(int state) throws RemoteException {
            showToast("onConnectStateChanged", macid + " state " + state);
           // updateConnectState(state);
                        if (state == 2) { // Connected
                showToast("BLE", "Device connected");
                            mainHandler.post(() -> channel.invokeMethod("connectionResult", "Device Connected"));


                // ✅ Authorize SDK if required (only if your SDK supports it)
                try {
                    int authCode = callRemoteIsAuthrize();
                    Log.d("BLE", "Authorization check: " + authCode);
                    if (authCode != 200) {
                        // You might need to call the correct method from SDK here
                        // Example: mService.authSdk(); or mService.setBindedInfo(...)
                        mService.setBindedInfo(CommonAttributes.BOND_ACTION_APP_START, CommonAttributes.BOND_STATE_NO, CommonAttributes.OS_TYPE);
                        Log.d("BLE", "Requested SDK authorization");
                    }
                } catch (Exception e) {
                    Log.e("BLE", "Auth error: " + e.getMessage());
                }

                // ✅ Set device time (if required by device)
                try {
                    mService.setDeviceTime();
                } catch (Exception e) {
                    Log.e("BLE", "Failed to set time: " + e.getMessage());
                }

                // ✅ Optional: Set user info
                try {
                    // Replace with real user data if needed
                    mService.setUserInfo(); // age, height, weight, gender
                } catch (Exception e) {
                    Log.e("BLE", "Failed to set user info: " + e.getMessage());
                }

            } else if (state == 0) {
                            mainHandler.post(() -> channel.invokeMethod("connectionResult", "Device Disconnected"));


                showToast("BLE", "Device disconnected");
                Log.d("BLE", "Device disconnected");
            } else {
                            mainHandler.post(() -> channel.invokeMethod("connectionResult", "Unhandled connect state: " + state));


                Log.d("BLE", "Unhandled connect state: " + state);
            }
        }


        @Override
        public void onScanCallback(final String deviceName, final String deviceMacAddress, final int rssi, String ver, String cid, String did, String bindFlag, String bindState, String serviceData)
                throws RemoteException {
            saveLog(String.format("onScanCallback <%1$s>[%2$s](%3$d)", deviceName, deviceMacAddress, rssi));

        }


        @Override
        public void onSetNotify(int result) throws RemoteException {
            showToast("onSetNotify", String.valueOf(result));
        }

        @Override
        public void onSetUserInfo(int result) throws RemoteException {
            showToast("onSetUserInfo", "" + result);
        }

        @Override
        public void onAuthSdkResult(int errorCode) throws RemoteException {
            showToast("onAuthSdkResult", errorCode + "");
        }

        @Override
        public void onGetDeviceTime(int result, String time) throws RemoteException {
            showToast("onGetDeviceTime", String.valueOf(time));
        }

        @Override
        public void onSetDeviceTime(int arg0) throws RemoteException {
            showToast("onSetDeviceTime", arg0 + "");
        }

        @Override
        public void onSetDeviceInfo(int arg0) throws RemoteException {
            showToast("onSetDeviceInfo", arg0 + "");
        }


        @Override
        public void onAuthDeviceResult(int arg0) throws RemoteException {
            showToast("onAuthDeviceResult", arg0 + "");
        }


        @Override
        public void onSetAlarm(int arg0) throws RemoteException {
            showToast("onSetAlarm", arg0 + "");
        }

        @Override
        public void onSendVibrationSignal(int arg0) throws RemoteException {
            showToast("onSendVibrationSignal", "result:" + arg0);
        }

        @Override
        public void onGetDeviceBatery(int arg0, int arg1)
                throws RemoteException {
            new Handler(Looper.getMainLooper()).post(() -> {
                channel.invokeMethod("batery", arg0 + "");
            });

            showToast("onGetDeviceBatery", "batery:" + arg0 + ", statu " + arg1);
        }


        @Override
        public void onSetDeviceMode(int arg0) throws RemoteException {
            showToast("onSetDeviceMode", "result:" + arg0);
        }

        @Override
        public void onSetHourFormat(int arg0) throws RemoteException {
            showToast("onSetHourFormat ", "result:" + arg0);

        }

        @Override
        public void setAutoHeartMode(int arg0) throws RemoteException {
            showToast("setAutoHeartMode ", "result:" + arg0);
        }


        @Override
        public void onGetCurSportData(int type, long timestamp, int step, int distance,
                                      int cal, int cursleeptime, int totalrunningtime, int steptime) throws RemoteException {
            Date date = new Date(timestamp * 1000);
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.getDefault());
            String time = sdf.format(date);
                        if (type == 0) {
                if (timestamp != 0) {
                    mainHandler.post(() -> channel.invokeMethod("timestamp", String.valueOf(timestamp)));
                }
                if (step != 0) {
                    mainHandler.post(() -> channel.invokeMethod("step", String.valueOf(step)));
                }
                if (distance != 0) {
                    mainHandler.post(() -> channel.invokeMethod("distance", String.valueOf(distance)));
                }
                if (cal != 0) {
                    mainHandler.post(() -> channel.invokeMethod("cal", String.valueOf(cal)));
                }
                if (cursleeptime != 0) {
                    mainHandler.post(() -> channel.invokeMethod("cursleeptime", String.valueOf(cursleeptime)));
                }

                if (steptime != 0) {
                    mainHandler.post(() -> channel.invokeMethod("steptime", String.valueOf(steptime)));
                }
            } else if (type == 1) {
                if (totalrunningtime != 0) {
                    mainHandler.post(() -> channel.invokeMethod("totalrunningtime", String.valueOf(totalrunningtime)));
                }
            }
            showToast("onGetCurSportData", "type : " + type + " , time :" + time + " , step: " + step + ", distance :" + distance + ", cal :" + cal + ", cursleeptime :" + cursleeptime + ", totalrunningtime:" + totalrunningtime);
        }

        @Override
        public void onGetSenserData(int result, long timestamp, int heartrate, int sleepstatu)
                throws RemoteException {
            Date date = new Date(timestamp * 1000);
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.getDefault());
            String time = sdf.format(date);
                        if(result==1){
                if(heartrate !=0){
                    mainHandler.post(() -> channel.invokeMethod("heartRate", String.valueOf(heartrate)));

                }
            }
            showToast("onGetSenserData", "result: " + result + ",time:" + time + ",heartrate:" + heartrate + ",sleepstatu:" + sleepstatu);

        }


        @Override
        public void onGetDataByDay(int type, long timestamp, int step, int heartrate)
                throws RemoteException {
            Date date = new Date(timestamp * 1000);
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.getDefault());
            String recorddate = sdf.format(date);
            showToast("onGetDataByDay", "type:" + type + ",time::" + recorddate + ",step:" + step + ",heartrate:" + heartrate);
            if (type == 2) {
                sleepcount++;
            }
        }

        @Override
        public void onGetDataByDayEnd(int type, long timestamp) throws RemoteException {
            Date date = new Date(timestamp * 1000);
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.getDefault());
            String recorddate = sdf.format(date);
            showToast("onGetDataByDayEnd", type + " time:" + recorddate + ",sleepcount:" + sleepcount);
            sleepcount = 0;
        }


        @Override
        public void onSetPhontMode(int arg0) throws RemoteException {
            showToast("onSetPhontMode", "result:" + arg0);
        }


        @Override
        public void onSetSleepTime(int arg0) throws RemoteException {
            showToast("onSetSleepTime", "result:" + arg0);
        }


        @Override
        public void onSetIdleTime(int arg0) throws RemoteException {
            showToast("onSetIdleTime", "result:" + arg0);
        }


        @Override
        public void onGetDeviceInfo(int version, String macaddress, String vendorCode,
                                    String productCode, int result) throws RemoteException {
            showToast("onGetDeviceInfo", "version :" + version + ",macaddress : " + macaddress + ",vendorCode : " + vendorCode + ",productCode :" + productCode + " , CRCresult :" + result);
            String fwVer = vendorCode + productCode + "V" + version;
//            SharedPreferences.Editor editor = sharedPreferences.edit();
//            editor.putString(CommonAttributes.FIRMWARE_VERSION + "-" + macid, fwVer);
//            editor.commit();
        }

        @Override
        public void onGetDeviceAction(int type) throws RemoteException {
            showToast("onGetDeviceAction", "type:" + type);
//            if(type == 5){
//                if(bAutoEcg){
//                    Intent intent = new Intent(MainActivity.this, EcgTestActivity.class);
//                    intent.putExtra("auto", true);
//                    startActivityForResult(intent, 0);
//                    bAutoEcg = false;
//                }
//            }
        }


        @Override
        public void onGetBandFunction(int result, boolean[] results) throws RemoteException {
            showToast("onGetBandFunction", "result : " + result + ", results :" + results.length);

            String function = "";
            for (int i = 0; i < results.length; i++) {
                function += String.valueOf((i + 1) + "=" + results[i] + " ");
            }
            showToast("onGetBandFunction", function);
        }

        @Override
        public void onSetLanguage(int arg0) throws RemoteException {
            showToast("onSetLanguage", "result:" + arg0);

        }


        @Override
        public void onSendWeather(int arg0) throws RemoteException {
            showToast("onSendWeather", "result:" + arg0);
        }


        @Override
        public void onSetAntiLost(int arg0) throws RemoteException {
            showToast("onSetAntiLost", "result:" + arg0);

        }


        @Override
        public void onReceiveSensorData(int arg0, int arg1, int arg2, int arg3,
                                        int arg4) throws RemoteException {
            showToast("onReceiveSensorData", "result:" + arg0 + " , " + arg1 + " , " + arg2 + " , " + arg3 + " , " + arg4);
        }

        @Override
        public void onSetBloodOxygenMode(int result) throws RemoteException {

        }

        @Override
        public void onReceiveSensorOxygenData(int Oxygen) throws RemoteException {

        }


        @Override
        public void onSetBloodPressureMode(int arg0) throws RemoteException {
            showToast("onSetBloodPressureMode", "result:" + arg0);
        }


        @Override
        public void onGetMultipleSportData(int flag, String recorddate, int mode, int value)
                throws RemoteException {
//            Date date = new Date(timestamp * 1000);
//            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.getDefault());
//            String recorddate = sdf.format(date);
            showToast("onGetMultipleSportData", "flag:" + flag + " , mode :" + mode + " recorddate:" + recorddate + " , value :" + value);
        }


        @Override
        public void onSetGoalStep(int result) throws RemoteException {
            showToast("onSetGoalStep", "result:" + result);
        }


        @Override
        public void onSetDeviceHeartRateArea(int result) throws RemoteException {
            showToast("onSetDeviceHeartRateArea", "result:" + result);
        }


        @Override
        public void onSensorStateChange(int type, int state)
                throws RemoteException {

            showToast("onSensorStateChange", "type:" + type + " , state : " + state);
        }

        @Override
        public void onReadCurrentSportData(int mode, String time, int step,
                                           int cal) throws RemoteException {

            showToast("onReadCurrentSportData", "mode:" + mode + " , time : " + time + " , step : " + step + " cal :" + cal);
        }

        @Override
        public void onGetOtaInfo(boolean isUpdate, String version, String path) throws RemoteException {
            showToast("onGetOtaInfo", "isUpdate " + isUpdate + " version " + version + " path " + path);
        }

        @Override
        public void onGetOtaUpdate(int step, int progress) throws RemoteException {
            showToast("onGetOtaUpdate", "step " + step + " progress " + progress);
        }

        @Override
        public void onSetDeviceCode(int result) throws RemoteException {
            showToast("onSetDeviceCode", "result " + result);
        }

        @Override
        public void onGetDeviceCode(byte[] bytes) throws RemoteException {
            showToast("onGetDeviceCode", "bytes " + SysUtils.printHexString(bytes));
        }

        @Override
        public void onCharacteristicChanged(String uuid, byte[] bytes) throws RemoteException {
//            showToast("onCharacteristicChanged", uuid + " " + SysUtils.printHexString(bytes));
        }

        @Override
        public void onCharacteristicWrite(String uuid, byte[] bytes, int status) throws RemoteException {
//            showToast("onCharacteristicWrite", status + " " + uuid + " " + SysUtils.printHexString(bytes));
        }

        @Override
        public void onSetEcgMode(int result, int state) throws RemoteException {
            showToast("onSetEcgMode", "result " + result + " state " + state);
        }

        @Override
        public void onGetEcgValue(int state, int[] values) throws RemoteException {
            showToast("onGetEcgValue", "state " + state + " value " + values.length);
            Intent intent = new Intent(SampleBleService.ECG_VALUE);
            intent.putExtra("values", values);
            sendBroadcast(intent);
        }

        @Override
        public void onGetEcgHistory(long timestamp, int number) throws RemoteException {
            showToast("onGetEcgHistory", "timestamp " + timestamp + " number " + number);

        }

        @Override
        public void onGetEcgStartEnd(int id, int state, long timestamp) throws RemoteException {
            showToast("onGetEcgStartEnd", "id " + id + " state " + state + " timestamp " + timestamp);

        }

        @Override
        public void onGetEcgHistoryData(int id, int[] values) throws RemoteException {
            showToast("onGetEcgHistoryData", "id " + id + " values " + values.length);

        }

        @Override
        public void onSetDeviceName(int result) throws RemoteException {
            showToast("onSetDeviceName", "result " + result);
        }

        @Override
        public void onGetDeviceRssi(int rssi) throws RemoteException {
            showToast("onGetDeviceRssi", "rssi " + rssi);
        }

        @Override
        public void onSetReminder(int result) throws RemoteException {
            showToast("onSetReminder", "result " + result);

        }

        @Override
        public void onSetReminderText(int result) throws RemoteException {
            showToast("onSetReminderText", "result " + result);

        }

        @Override
        public void onSetBPAdjust(int result) throws RemoteException {
            showToast("onSetBPAdjust", "result " + result);

        }

        @Override
        public void onSetTemperatureMode(int result) throws RemoteException {
            showToast("onSetTemperatureMode", "result " + result);

        }

        @Override
        public void onGetTemperatureData(int surfaceTemp,int bodyTemp) throws RemoteException {
            showToast("onGetTemperatureData", "surfaceTemp " + surfaceTemp + ", bodyTemp" + bodyTemp);

        }

        @Override
        public void onTemperatureModeChange(int enable) throws RemoteException {
            showToast("onTemperatureModeChange", "enable " + enable);
        }

        @Override
        public void onGetDeviceDial(String productType, String productId, int watchWidth, int watchHeight, int unitWidth, int colorMode, int isCustom, int dialId, int reviewWatchWidth, int reviewWatchHeight, int shapeType) throws RemoteException {
            showToast("onGetDeviceDial", productType + "," + productId + "," + watchWidth + "," + watchHeight + "," + unitWidth + "," + colorMode + "," + isCustom + "," + reviewWatchWidth + "," + reviewWatchHeight + "," + shapeType);

            SharedPreferences.Editor editor = sharedPreferences.edit();
            editor.putString(CommonAttributes.FUNCTION_DIAL_PRODUCTTYPE + "-" + macid, productType);
            editor.putString(CommonAttributes.FUNCTION_DIAL_PRODUCTID + "-" + macid, productId);
            editor.putString(CommonAttributes.FUNCTION_DIAL_ID + "-" + macid, String.valueOf(dialId));
            editor.apply();

            deviceColorType = colorMode;
            deviceShapeType = shapeType;
            deviceWatchWidth = watchWidth;
            deviceWatchHeight = watchHeight;
            deviceWatchUnitWidth = unitWidth;
            deviceWatchReviewWidth = reviewWatchWidth;
            deviceWatchReviewHeight = reviewWatchHeight;
        }

        @Override
        public void onSetDeviceDialState() throws RemoteException {
            showToast("onSetDeviceDialState", "");
        }

        @Override
        public void onSetDeviceWallpaperState() throws RemoteException {
            showToast("onSetDeviceWallpaperState", "");
        }

        @Override
        public void onEditDeviceDialCustom() throws RemoteException {
            showToast("onEditDeviceDialCustom", "");
        }

        @Override
        public void onGetDeviceDialCustom(int timePos, int timeAboveContent, int timeBelowContent, int fontColorType) throws RemoteException {
            showToast("onGetDeviceDialCustom", timePos + "," + timeAboveContent + "," + timeBelowContent + "," + fontColorType);
        }

        @Override
        public void onSetFemaleReminder() throws RemoteException {
            showToast("onSetFemaleReminder", "");
        }

        @Override
        public void onNotifyClassicBtName(String deviceBtName) throws RemoteException {
            showToast("onNotifyClassicBtName", deviceBtName);
            mClassicBtDeviceBtName = deviceBtName;
        }

        @Override
        public void onNotifyClassicBtInfo(int btState, int pareState, String deviceMac, String phoneMac) throws RemoteException {
            showToast("onNotifyClassicBtInfo", btState + "," + pareState + "," + deviceMac + "," + phoneMac);
            mClassicBtDeviceBtName = "";
            if(btState == 1) {
                // "00:11:22:33:AA:BB"

                boolean bBonded = false;
                //得到所有已配对的蓝牙适配器对象
                BluetoothAdapter adapter = BluetoothAdapter.getDefaultAdapter();
                Set<BluetoothDevice> devices = adapter.getBondedDevices();
                if(devices.size() > 0) {
                    for (Iterator iterator = devices.iterator(); iterator.hasNext(); ) {
                        BluetoothDevice bluetoothDevice = (BluetoothDevice) iterator.next();
                        //得到远程已配对蓝牙设备的mac地址
                        saveLog("onNotifyClassicBtInfo : " + bluetoothDevice.getAddress() + " type: " + bluetoothDevice.getType());
                        if(bluetoothDevice.getAddress().equalsIgnoreCase(deviceMac)) {
                            bBonded = true;
                            saveLog("device bonded already");
                        }
                    }
                }

                if(pareState != 1) {
                    String regex = "(.{2})";
                    deviceMac = deviceMac.replaceAll(regex, "$1:");
                    deviceMac = deviceMac.substring(0, deviceMac.length() - 1);
                    saveLog("device mac: " + deviceMac);
                    BluetoothDevice bd = BluetoothAdapter.getDefaultAdapter().getRemoteDevice(deviceMac);

                    Intent intent = new Intent(CommonAttributes.ACTION_NOTIFY_CLASSIC_BT_CREATE_BOND);
                    intent.putExtra("device", bd);
                    sendBroadcastWithPackage(intent);
                }
            }
        }

        @Override
        public void onNotifyContactCrc(String contactCrc) throws RemoteException {
            showToast("onNotifyContactCrc", contactCrc);
        }

        @Override
        public void onNotifyAppId(String appId) throws RemoteException {
            showToast("onNotifyAppId", appId);
        }

        @Override
        public void onGetPhoneVolume() throws RemoteException {
            showToast("onGetPhoneVolume", "");
        }

        @Override
        public void onNotifyBindedInfo(int action, int state) throws RemoteException {
            showToast("onNotifyBindedInfo", String.valueOf(action) + ", " + String.valueOf(state));

            switch(action) {
                case CommonAttributes.BOND_ACTION_INIT:
                    if(state == CommonAttributes.BOND_STATE_NO) {
                        try {
                            mService.setBindedInfo(CommonAttributes.BOND_ACTION_APP_START, CommonAttributes.BOND_STATE_NO, CommonAttributes.OS_TYPE);
                        } catch (RemoteException e) {
                            e.printStackTrace();
                        }
                    }
                    else if(state == CommonAttributes.BOND_STATE_YES) {
                    }
                    break;
                case CommonAttributes.BOND_ACTION_ACK:
                    try {
                        mService.setBindedInfo(CommonAttributes.BOND_ACTION_SUCCESS, CommonAttributes.BOND_STATE_NO, CommonAttributes.OS_TYPE);
                    } catch (RemoteException e) {
                        e.printStackTrace();
                    }
                    break;
                case CommonAttributes.BOND_ACTION_ACK_CANCEL:
                    saveLog("onNotifyBindedInfo : disconnect device");
                    // update sync state

                    Intent intent = new Intent(CommonAttributes.ACTION_NOTIFY_UNBOND_ACK);
                    sendBroadcastWithPackage(intent);
                    break;
                case CommonAttributes.BOND_ACTION_SUCCESS:
                    saveLog("onNotifyBindedInfo : bonded confirm");
                    break;
                case CommonAttributes.BOND_ACTION_UNBOND_ACK:
                    saveLog("onNotifyBindedInfo : unbond device ack");
                    // update sync state

                    intent = new Intent(CommonAttributes.ACTION_NOTIFY_UNBOND_ACK);
                    sendBroadcastWithPackage(intent);
                    break;
                default:
                    break;
            }
        }

        @Override
        public void onGetDeviceState(boolean bHandOfflight, boolean bVibrate, boolean bNoDisturb) throws RemoteException {
            showToast("onGetDeviceState", String.valueOf(bHandOfflight) + ", " + String.valueOf(bVibrate) + ", " + String.valueOf(bNoDisturb));
        }

        @Override
        public void onNotifyECardNeedUpdate(byte[] bytes) throws RemoteException {
            ArrayList<ECardInfoItem> alItem = new ArrayList<>();
            ECardInfoItem item = new ECardInfoItem();
            item.setEcardId(1);
            item.setName("111");
            item.setContent("111...");
            alItem.add(item);

//            item = new ECardInfoItem();
//            item.setEcardId(2);
//            item.setName("222");
//            item.setContent("222...");
//            alItem.add(item);
//
//            item = new ECardInfoItem();
//            item.setEcardId(3);
//            item.setName("333");
//            item.setContent("333...");
//            alItem.add(item);
//
//            item = new ECardInfoItem();
//            item.setEcardId(4);
//            item.setName("444");
//            item.setContent("444...");
//            alItem.add(item);
//
//            item = new ECardInfoItem();
//            item.setEcardId(5);
//            item.setName("555");
//            item.setContent("555...");
//            alItem.add(item);
//
//            item = new ECardInfoItem();
//            item.setEcardId(6);
//            item.setName("666");
//            item.setContent("666...");
//            alItem.add(item);
//
//            item = new ECardInfoItem();
//            item.setEcardId(7);
//            item.setName("777");
//            item.setContent("777...");
//            alItem.add(item);
//
//            item = new ECardInfoItem();
//            item.setEcardId(8);
//            item.setName("888");
//            item.setContent("888...");
//            alItem.add(item);
//
//            item = new ECardInfoItem();
//            item.setEcardId(9);
//            item.setName("999");
//            item.setContent("999...");
//            alItem.add(item);
//
//            item = new ECardInfoItem();
//            item.setEcardId(10);
//            item.setName("aaa");
//            item.setContent("aaa...");
//            alItem.add(item);

            ECardInfo info = new ECardInfo(alItem);
            mService.setECardInfoContent(info);
        }

        @Override
        public void onNotifySmsRspNeedUpdate(byte[] bytes) throws RemoteException {
            ArrayList<SmsRspInfoItem> alItem = new ArrayList<>();
            SmsRspInfoItem item = new SmsRspInfoItem();
            item.setSmsRspId(1);
            item.setContent("111");
            alItem.add(item);

            item = new SmsRspInfoItem();
            item.setSmsRspId(2);
            item.setContent("222");
            alItem.add(item);

            item = new SmsRspInfoItem();
            item.setSmsRspId(3);
            item.setContent("333");
            alItem.add(item);

            SmsRspInfo info = new SmsRspInfo(alItem);
            mService.setSmsRspInfoContent(info);
        }

        @Override
        public void onNotifySmsRspSend(int id, String phoneNum) throws RemoteException {
            //TODO
            saveLog("onNotifySmsRspSend id = " + id + ", phoneNum = " + phoneNum);
        }

        @Override
        public void onGetChatgptAction(int type) throws RemoteException {
            //TODO
            saveLog("onGetChatgptAction type = " + type);
        }

        @Override
        public void onGetFactoryTestData(byte[] bytes) throws RemoteException {
            saveLog("onGetFactoryTestData data = " + bytes.toString());
            Intent intent = new Intent(SampleBleService.FACTORYMODE_TEST_VALUE);
            intent.putExtra("values", bytes);
            sendBroadcast(intent);
        }

        @Override
        public void onNotifyDialJsonContent(String content) throws RemoteException {
            saveLog("onNotifyDialJsonContent content = " + content);
            Intent intent = new Intent(CommonAttributes.ACTION_NOTIFY_DIAL_JSON_CONTENT);
            intent.putExtra("content", content);
            sendBroadcast(intent);
        }

        @Override
        public void onGetSportSteps(int steps) throws RemoteException {

        }

        @Override
        public void onDeviceTestCmd() throws RemoteException {

        }

        @Override
        public int onGetEqInfo2(int mode, int gain, int eqCount, int[] eqs) throws RemoteException {
            return 0;
        }

        @Override
        public int onSetEqInfo2(int mode, int gain, int eqCount, int[] eqs) throws RemoteException {
            return 0;
        }

        @Override
        public void onGetWifiState(int connectState, String ipaddr, String username, String password, int port) throws RemoteException {
            saveLog("onGetWifiState connectState = " + connectState + " , onGetWifiState ipaddr = " + ipaddr + " , username = " + username + " , password = " + password + " , port = " + port);

            String regex = "(.{2})";
            String tempIpAddr = ipaddr.replaceAll(regex, "$1:");
            tempIpAddr = tempIpAddr.substring(0, tempIpAddr.length() - 1);
            saveLog("ipaddr: " + tempIpAddr);
            String[] addrItems = tempIpAddr.split(":");
            List<String> decAddrItems = new ArrayList<>();

//            int index = 0;
//            for(String item: addrItems) {
//                String decAddr = SysUtils.hexToString(item);
//                decAddrItems.add(decAddr);
//                index++;
//            }
//
//            String newDecIpAddr = String.join(".", decAddrItems);
//
//            File sdcardDir = getExternalFilesDir(CommonAttributes.P_MEDIA_PATH);
//            String path = sdcardDir.getPath() + "/";
//
//            new FtpDownloadTask().execute(newDecIpAddr, String.valueOf(port), username, password, path);
        }

        @Override
        public void onGetWifiSsidCount(int ssidCount) throws RemoteException {
            saveLog("onGetWifiSsidCount ssidCount = " + ssidCount);
        }

        @Override
        public void onGetWifiSsid(int endFlag, int partId, int curId, int signal, String ssidContent) throws RemoteException {
            saveLog("onGetWifiSsid endFlag = " + endFlag + " , partId = " + partId + " , curId = " + curId + " , signal = " + signal + " , ssidContent = " + ssidContent);
        }

        @Override
        public void onGetDeviceFileState(int fileCount) throws RemoteException {
            saveLog("onGetDeviceFileState fileCount = " + fileCount);
        }

        @Override
        public void onNotifyDeviceSystemStateInfo(int state) throws RemoteException {
            saveLog("onNotifyDeviceSystemStateInfo state = " + state);
        }

    };



    private BroadcastReceiver broadcastReceiver = new BroadcastReceiver() {
        @Override
        public void onReceive(Context context, Intent intent) {
            String action = intent.getAction();
            if (action == null)
                return;
            if (action.equalsIgnoreCase(SampleBleService.ECG_SWITCH)) {
                boolean state = intent.getBooleanExtra("state", false);
                int mode = intent.getIntExtra("mode", 0);
                try {
                    mService.setEcgMode(state, mode);
                } catch (RemoteException e) {
                    e.printStackTrace();
                }
            } else if (action.equalsIgnoreCase(SampleBleService.FACTORYMODE_TEST_SWITCH)) {
                boolean mode = intent.getBooleanExtra("mode", false);
                try {
                    mService.startFactoryTestMode(mode);
                } catch (RemoteException e) {
                    e.printStackTrace();
                }
            } else if (action.equalsIgnoreCase(CommonAttributes.ACTION_NOTIFY_CLASSIC_BT_NEED_CONNECT)) {
                new Handler().postDelayed(new Runnable() {
                    @Override
                    public void run() {
                        androidx.appcompat.app.AlertDialog alertDialog = new androidx.appcompat.app.AlertDialog.Builder(MyApplication.getContext())
                                .setMessage(MyApplication.getContext().getString(R.string.msg_bt_pair_error) + mClassicBtDeviceBtName)
                                .setPositiveButton(R.string.action_bt_setting, new DialogInterface.OnClickListener() {
                                    @Override
                                    public void onClick(DialogInterface dialog, int which) {
                                        Intent intent = new Intent(Settings.ACTION_BLUETOOTH_SETTINGS);
                                        MyApplication.getContext().startActivity(intent);

                                    }
                                })
                                .setNegativeButton(R.string.action_cancel, null).create();
                        alertDialog.show();
                    }
                }, 1000);
            } else if (action.equalsIgnoreCase(CommonAttributes.ACTION_NOTIFY_CLASSIC_BT_RETRY_BOND)) {
                // retry 10 times 100 ms delay
                String deviceMac = intent.getStringExtra("deviceMac");
                BluetoothDevice bd = BluetoothAdapter.getDefaultAdapter().getRemoteDevice(deviceMac);
                tryBondDevice(bd, CommonAttributes.MAX_RETRY_BOND_TIMES);
            } else if (action.equalsIgnoreCase(CommonAttributes.ACTION_NOTIFY_CLASSIC_BT_CREATE_BOND)) {
                BluetoothDevice bdBond = intent.getParcelableExtra("device");
                boolean bResultBond = SysUtils.boundDeviceAPI(bdBond);
                saveLog("create bond device: " + bResultBond);
            } else if (action.equalsIgnoreCase(CommonAttributes.ACTION_REQUEST_DIAL_JSON_CONTENT)) {
                String fw = intent.getStringExtra("fw");
                try {
                    saveLog("request dial json content: " + fw);
                    mService.getDialServerInfo(fw);
                } catch (RemoteException e) {
                    e.printStackTrace();
                }
            }
        }
    };

    Handler updateConnectStateHandler = new Handler(new Handler.Callback() {
        @Override
        public boolean handleMessage(Message msg) {
            //super.handleMessage(msg);
            Bundle data = msg.getData();
            int state = data.getInt("state");

            if (state == 2) {
                if (mService != null) {
                    try {
                        mService.getCurSportData();
                        mService.getDeviceBatery();
                        //callRemoteSetHeartRateMode();
                    } catch (RemoteException e) {
                        e.printStackTrace();
                    }
                }
                handler.post(helloRunnable);
                channel.invokeMethod("connectionResult", "Connected");
                Log.d("Connection State", "Connected");
            } else {
                channel.invokeMethod("connectionResult", "Not Connected");
                Log.d("Connection State", "Not Connected");
            }
            return true;
        }
    });


    public static void callRemoteConnect(String name, String mac) {
        if (mac == null || mac.length() == 0) {
            Toast.makeText(MyApplication.getContext(), "ble device mac address is not correctly!", Toast.LENGTH_SHORT).show();
            return;
        }
        if (mService != null) {
            try {
                macid = mac;
                mService.connectBt(name, mac);
            } catch (RemoteException e) {
                e.printStackTrace();
                Toast.makeText(MyApplication.getContext(), "Remote call error!", Toast.LENGTH_SHORT).show();
            }
        } else {
            Toast.makeText(MyApplication.getContext(), "Service is not available yet!", Toast.LENGTH_SHORT).show();
        }
    }

    protected void updateConnectState(int state) {

        Message msg = new Message();
        Bundle data = new Bundle();
        data.putInt("state", state);
        msg.setData(data);
        updateConnectStateHandler.sendMessage(msg);
    }


    public void saveLog(String content) {
        Log.d(TAG, content);
        if (CheckUtil.hasPermission(MyApplication.getContext(), Manifest.permission.WRITE_EXTERNAL_STORAGE))
            SysUtils.writeTxtToFile(MyApplication.getContext(), content, CommonAttributes.P_LOG_PATH, SysUtils.getDateString(new Date(), 0, 2) + "-demo.log");
    }

    void showToast(String v, String v1) {
        String RESPONSE = v + "  :  " + v1;
        Log.d("RESPONSE", RESPONSE);


    }

    public void sendBroadcastWithPackage(Intent intent) {
        intent.setPackage(AppMng.PROCESS_NAME);
        MyApplication.getContext().sendBroadcast(intent);
    }

    private boolean callRemoteIsConnected() {
        boolean isConnected = false;
        if (mService != null) {
            try {
                isConnected = mService.isConnectBt();
            } catch (RemoteException e) {
                e.printStackTrace();
                Toast.makeText(MyApplication.getContext(), "Remote call error!", Toast.LENGTH_SHORT).show();
            }
        } else {
            Toast.makeText(MyApplication.getContext(), "Service is not available yet!", Toast.LENGTH_SHORT).show();
        }

        return isConnected;
    }

    private int callRemoteIsAuthrize() {
        int isAuthrize = 0;
        if (mService != null) {
            try {
                isAuthrize = mService.isAuthrize();
            } catch (RemoteException e) {
                e.printStackTrace();
                Toast.makeText(MyApplication.getContext(), "Remote call error!", Toast.LENGTH_SHORT).show();
            }
        } else {
            Toast.makeText(MyApplication.getContext(), "Service is not available yet!", Toast.LENGTH_SHORT).show();
        }

        return isAuthrize;
    }

    private String callRemoteGetConnectedDevice() {
        String deviceMac = "";
        if (mService != null) {
            try {
                deviceMac = mService.getConnectedDevice();
            } catch (RemoteException e) {
                e.printStackTrace();
                Toast.makeText(MyApplication.getContext(), "Remote call error!", Toast.LENGTH_SHORT).show();
            }
        } else {
            Toast.makeText(MyApplication.getContext(), "Service is not available yet!", Toast.LENGTH_SHORT).show();
        }
        return deviceMac;
    }

    private void callRemoteSetHeartRateMode() {
        if (mService != null) {
            try {
                mService.setHeartRateMode(true, 60, 0);
            } catch (RemoteException e) {
                e.printStackTrace();
            }
        } else {
            Toast.makeText(this, "Service is not available yet!", Toast.LENGTH_SHORT).show();
        }
    }

    private void disconnectBt() {
        if (mService != null) {
            try {
                mService.disconnectBt(true);
            } catch (RemoteException e) {
                e.printStackTrace();
            }
        } else {
            Toast.makeText(this, "Service is not available yet!", Toast.LENGTH_SHORT).show();
        }
    }


    private void tryBondDevice(BluetoothDevice bd, final int leftTimes) {
        new Handler().postDelayed(new Runnable() {
            @Override
            public void run() {
                boolean bResult = SysUtils.boundDeviceAPI(bd);
                saveLog("create bond device " + leftTimes + " : " + bResult);
                if (leftTimes > 0) {
                    int times = leftTimes - 1;
                    tryBondDevice(bd, times);
                }
            }
        }, 100);
    }


    private final Runnable helloRunnable = new Runnable() {
        @Override
        public void run() {
            if (mService != null) {
                try {
                    mService.getCurSportData();
                    mService.getDeviceBatery();
                    //callRemoteSetHeartRateMode();
                } catch (RemoteException e) {
                    e.printStackTrace();
                }
            }
            handler.postDelayed(this, 15000); // Run again after 15 seconds
        }
    };// Delay = 0ms, repeat every 5000ms


}
