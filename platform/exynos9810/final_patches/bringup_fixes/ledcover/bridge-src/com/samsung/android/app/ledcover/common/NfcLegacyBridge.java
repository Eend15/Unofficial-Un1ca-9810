package com.samsung.android.app.ledcover.common;

import android.nfc.NfcAdapter;
import android.os.Binder;
import android.os.IBinder;
import android.os.Parcel;
import android.os.ServiceManager;
import android.os.SystemClock;
import android.util.Log;

/**
 * Synchronous LED cover transport for the stock S9 LED cover apps.
 *
 * The apps were written for the old NfcAdapter.sem*LedCover* calls, which
 * returned the cover response directly. One UI 9 keeps those entry points on
 * ISamsungNfcAdapter only as stubs; the real work moved to INfcCoverAdapter,
 * which answers through INfcCoverCallbacks. This class opens a type 0 (LED)
 * cover session and waits for each callback so the callers keep their
 * blocking start/transceive/stop flow.
 */
public final class NfcLegacyBridge {
    private static final String TAG = "LedCoverNfcBridge";

    private static final String NFC_ADAPTER = "com.samsung.android.nfc.adapter.ISamsungNfcAdapter";
    private static final String COVER_ADAPTER = "com.samsung.android.nfc.adapter.cover.INfcCoverAdapter";
    private static final String COVER_CALLBACKS = "com.samsung.android.nfc.adapter.cover.INfcCoverCallbacks";

    // ISamsungNfcAdapter
    private static final int TX_GET_COVER_SERVICE = 27;
    private static final int TX_WIRELESS_CHARGE = 7;
    // INfcCoverAdapter
    private static final int TX_START_COVER = 1;
    private static final int TX_TRANSCEIVE_COVER = 2;
    private static final int TX_STOP_COVER = 3;
    // INfcCoverCallbacks
    private static final int CB_STARTED = 1;
    private static final int CB_START_FAILED = 2;
    private static final int CB_TRANSCEIVED = 3;
    private static final int CB_TRANSCEIVE_FAILED = 4;
    private static final int CB_CLOSED = 5;

    private static final int COVER_TYPE_LED = 0;
    private static final long START_TIMEOUT_MS = 3000;
    private static final long TRANSCEIVE_TIMEOUT_MS = 3000;
    private static final long STOP_TIMEOUT_MS = 1500;

    private static final Object sLock = new Object();
    private static final Binder sToken = new Binder();
    private static final Callbacks sCallbacks = new Callbacks();
    private static boolean sSessionOpen;

    private NfcLegacyBridge() {}

    private static final class Callbacks extends Binder {
        private int mEvent;
        private byte[] mData;

        synchronized void reset() {
            mEvent = 0;
            mData = null;
        }

        private synchronized void post(int event, byte[] data) {
            mEvent = event;
            mData = data;
            notifyAll();
        }

        synchronized int await(long timeoutMs) {
            long end = SystemClock.uptimeMillis() + timeoutMs;
            while (mEvent == 0) {
                long left = end - SystemClock.uptimeMillis();
                if (left <= 0) {
                    break;
                }
                try {
                    wait(left);
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                    break;
                }
            }
            return mEvent;
        }

        synchronized byte[] data() {
            return mData;
        }

        @Override
        protected boolean onTransact(int code, Parcel data, Parcel reply, int flags) {
            if (code < CB_STARTED || code > CB_CLOSED) {
                try {
                    return super.onTransact(code, data, reply, flags);
                } catch (Exception e) {
                    return false;
                }
            }
            data.enforceInterface(COVER_CALLBACKS);
            byte[] bytes = null;
            int reason = 0;
            switch (code) {
                case CB_STARTED:
                case CB_TRANSCEIVED:
                    bytes = data.createByteArray();
                    break;
                case CB_START_FAILED:
                case CB_TRANSCEIVE_FAILED:
                    reason = data.readInt();
                    bytes = data.createByteArray();
                    break;
                case CB_CLOSED:
                    reason = data.readInt();
                    break;
            }
            if (code != CB_TRANSCEIVED) {
                Log.i(TAG, "cover callback " + code + " reason=" + reason);
            }
            post(code, bytes);
            if (reply != null) {
                reply.writeNoException();
            }
            return true;
        }
    }

    private static IBinder nfcService() {
        return ServiceManager.getService("samsungnfc");
    }

    private static IBinder coverService() throws Exception {
        IBinder nfc = nfcService();
        if (nfc == null) {
            return null;
        }
        Parcel data = Parcel.obtain();
        Parcel reply = Parcel.obtain();
        try {
            data.writeInterfaceToken(NFC_ADAPTER);
            nfc.transact(TX_GET_COVER_SERVICE, data, reply, 0);
            reply.readException();
            return reply.readStrongBinder();
        } finally {
            reply.recycle();
            data.recycle();
        }
    }

    private static void call(IBinder cover, int code, byte[] payload, boolean start) throws Exception {
        Parcel data = Parcel.obtain();
        Parcel reply = Parcel.obtain();
        try {
            data.writeInterfaceToken(COVER_ADAPTER);
            if (start) {
                data.writeInt(COVER_TYPE_LED);
                data.writeStrongBinder(sToken);
                data.writeStrongBinder(sCallbacks);
            } else {
                data.writeByteArray(payload);
            }
            cover.transact(code, data, reply, 0);
            reply.readException();
        } finally {
            reply.recycle();
            data.recycle();
        }
    }

    private static boolean stopLocked(IBinder cover) throws Exception {
        sCallbacks.reset();
        call(cover, TX_STOP_COVER, null, false);
        boolean closed = sCallbacks.await(STOP_TIMEOUT_MS) == CB_CLOSED;
        sSessionOpen = false;
        return closed;
    }

    public static byte[] start(NfcAdapter adapter) {
        synchronized (sLock) {
            try {
                IBinder cover = coverService();
                if (cover == null) {
                    Log.w(TAG, "start: cover service unavailable");
                    return null;
                }
                if (sSessionOpen) {
                    stopLocked(cover);
                }
                sCallbacks.reset();
                call(cover, TX_START_COVER, null, true);
                int event = sCallbacks.await(START_TIMEOUT_MS);
                if (event == CB_STARTED) {
                    sSessionOpen = true;
                    return sCallbacks.data();
                }
                Log.w(TAG, "start: failed, event=" + event);
                if (event == 0) {
                    // A late start would leave the session open; close it.
                    stopLocked(cover);
                }
            } catch (Exception e) {
                Log.w(TAG, "start", e);
            }
            return null;
        }
    }

    public static boolean stop(NfcAdapter adapter) {
        synchronized (sLock) {
            try {
                IBinder cover = coverService();
                if (cover == null) {
                    return false;
                }
                return stopLocked(cover);
            } catch (Exception e) {
                Log.w(TAG, "stop", e);
                sSessionOpen = false;
                return false;
            }
        }
    }

    public static byte[] transceive(NfcAdapter adapter, byte[] command) {
        synchronized (sLock) {
            try {
                IBinder cover = coverService();
                if (cover == null) {
                    return null;
                }
                sCallbacks.reset();
                call(cover, TX_TRANSCEIVE_COVER, command, false);
                int event = sCallbacks.await(TRANSCEIVE_TIMEOUT_MS);
                if (event == CB_TRANSCEIVED) {
                    return sCallbacks.data();
                }
                Log.w(TAG, "transceive: failed, event=" + event);
            } catch (Exception e) {
                Log.w(TAG, "transceive", e);
            }
            return null;
        }
    }

    // LedCoverService pauses NFC wireless charging while it talks to the cover.
    public static boolean wirelessCharge(NfcAdapter adapter, boolean enable) {
        IBinder nfc = nfcService();
        if (nfc == null) {
            return false;
        }
        Parcel data = Parcel.obtain();
        Parcel reply = Parcel.obtain();
        try {
            data.writeInterfaceToken(NFC_ADAPTER);
            data.writeInt(enable ? 1 : 0);
            nfc.transact(TX_WIRELESS_CHARGE, data, reply, 0);
            reply.readException();
            return reply.readInt() != 0;
        } catch (Exception e) {
            Log.w(TAG, "wirelessCharge", e);
            return false;
        } finally {
            reply.recycle();
            data.recycle();
        }
    }

    // Stopping the cover session hands NFC back on One UI 9.
    public static boolean restore(NfcAdapter adapter) {
        return true;
    }
}
