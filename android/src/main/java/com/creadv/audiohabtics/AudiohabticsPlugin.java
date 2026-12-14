package com.creadv.audiohabtics;

import android.media.audiofx.AudioEffect;
import android.media.audiofx.HapticGenerator;
import android.os.Build;

import androidx.annotation.NonNull;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;

public class AudiohabticsPlugin implements FlutterPlugin, MethodChannel.MethodCallHandler {
    private MethodChannel channel;
    private AudioEffect effect;

    @Override
    public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {
        channel = new MethodChannel(binding.getBinaryMessenger(), "audiohabtics");
        channel.setMethodCallHandler(this);
    }

    @Override
    public void onMethodCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
        try {
            switch (call.method) {
                case "isSupported":
                    result.success(isSupported());
                    break;
                case "enable":
                    Object id = call.arguments;
                    if (!(id instanceof Integer) || (Integer) id <= 0) {
                        result.error("INVALID_SESSION", "Pass a positive audio session ID.", null);
                        return;
                    }
                    result.success(enable((Integer) id));
                    break;
                case "disable":
                    disable();
                    result.success(null);
                    break;
                default:
                    result.notImplemented();
            }
        } catch (RuntimeException e) {
            result.error("AUDIO_HAPTICS_ERROR", e.getMessage(), null);
        }
    }

    @Override
    public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
        channel.setMethodCallHandler(null);
        channel = null;
        disable();
    }

    private boolean isSupported() {
        return Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && HapticGenerator.isAvailable();
    }

    private boolean enable(int sessionId) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S || !HapticGenerator.isAvailable()) {
            return false;
        }

        disable();
        AudioEffect next = HapticGenerator.create(sessionId);
        if (next == null) {
            return false;
        }

        try {
            if (next.setEnabled(true) != AudioEffect.SUCCESS) {
                return false;
            }
            effect = next;
            return true;
        } finally {
            if (effect == null) {
                next.release();
            }
        }
    }

    private void disable() {
        if (effect == null) {
            return;
        }

        AudioEffect old = effect;
        effect = null;
        old.release();
    }
}
