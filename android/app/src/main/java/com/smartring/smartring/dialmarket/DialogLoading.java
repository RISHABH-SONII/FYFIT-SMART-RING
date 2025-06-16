package com.smartring.smartring.dialmarket;
import android.content.Context;
import android.os.Bundle;
import androidx.appcompat.app.AlertDialog;
import com.smartring.smartring.R;


public class DialogLoading extends AlertDialog {
    public DialogLoading(Context context) {
        super(context, R.style.Dialog);
        this.setCanceledOnTouchOutside(false);
    }
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.dialog_loading);
    }

    @Override
    public void show() {
        super.show();
    }

}
