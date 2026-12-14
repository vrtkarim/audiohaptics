package com.creadv.audiohabtics_example;

import android.media.AudioAttributes;
import android.media.MediaPlayer;
import android.os.Build;

import androidx.annotation.NonNull;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {
    private MediaPlayer player;
    private MethodChannel channel;

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine engine) {
        super.configureFlutterEngine(engine);
        channel = new MethodChannel(engine.getDartExecutor().getBinaryMessenger(), "audiohabtics/demo");
        channel.setMethodCallHandler((call, result) -> {
            try {
                switch (call.method) {
                    case "loadAudio":
                        result.success(loadAudio());
                        break;
                    case "playAudio":
                        player.start();
                        result.success(null);
                        break;
                    case "stopAudio":
                        stopAudio();
                        result.success(null);
                        break;
                    default:
                        result.notImplemented();
                }
            } catch (RuntimeException e) {
                result.error("DEMO_AUDIO_ERROR", e.getMessage(), null);
            }
        });
    }

    private int loadAudio() {
        stopAudio();
        AudioAttributes.Builder attrs = new AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_MEDIA)
                .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC);
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            attrs.setHapticChannelsMuted(false);
        }
        player = MediaPlayer.create(this, R.raw.beat, attrs.build(), 0);
        if (player == null) {
            throw new IllegalStateException("Could not load the beat.");
        }

        player.setLooping(true);
        return player.getAudioSessionId();
    }

    private void stopAudio() {
        if (player != null) {
            player.release();
            player = null;
        }
    }

    @Override
    public void cleanUpFlutterEngine(@NonNull FlutterEngine engine) {
        channel.setMethodCallHandler(null);
        stopAudio();
        super.cleanUpFlutterEngine(engine);
    }
}
