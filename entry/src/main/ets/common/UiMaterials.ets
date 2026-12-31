import { uiMaterial } from '@kit.ArkUI';

export function glassMaterial(style: uiMaterial.ImmersiveStyle): uiMaterial.ImmersiveMaterial {
  return new uiMaterial.ImmersiveMaterial({
    style: style,
    interactive: true,
    lightEffect: {},
    applyShadow: true
  });
}

export function cardMaterial(style: uiMaterial.ImmersiveStyle): uiMaterial.ImmersiveMaterial {
  return new uiMaterial.ImmersiveMaterial({
    style: style,
    interactive: true,
    lightEffect: {},
    applyShadow: false
  });
}

export function glassButtonMaterial(): uiMaterial.ImmersiveMaterial {
  return new uiMaterial.ImmersiveMaterial({
    style: uiMaterial.ImmersiveStyle.THIN,
    colorInvert: true,
    interactive: true,
    lightEffect: {},
    applyShadow: true
  });
}
