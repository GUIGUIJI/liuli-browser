import { vibrator } from '@kit.SensorServiceKit';

let hapticGlobalEnabled: boolean = true;

export function syncHapticEnabled(enabled: boolean): void {
  hapticGlobalEnabled = enabled;
}

export function hapticTapDefault(duration: number = 30): void {
  hapticTap(hapticGlobalEnabled, duration);
}

function vibrateTime(ms: number): void {
  try {
    vibrator.startVibration({ type: 'time', duration: ms }, { id: 0, usage: 'notification' }).catch(() => {
      try {
        vibrator.startVibration({ type: 'time', duration: ms }, { id: 0, usage: 'touch' }).catch(() => {
        });
      } catch (e) {
      }
    });
  } catch (e) {
  }
}

export function hapticTap(enabled: boolean, duration: number = 30): void {
  if (!enabled) {
    return;
  }
  const ms: number = Math.max(40, Math.round(duration));
  let supported: boolean = false;
  try {
    supported = vibrator.isSupportEffectSync('haptic.common.click');
  } catch (e) {
    supported = false;
  }
  if (supported) {
    try {
      vibrator.startVibration({
        type: 'preset',
        effectId: 'haptic.common.click',
        count: 1
      }, { id: 0, usage: 'notification' }).catch(() => {
        setTimeout(() => {
          vibrateTime(ms);
        }, 30);
      });
      return;
    } catch (e) {
    }
  }
  vibrateTime(ms);
}
