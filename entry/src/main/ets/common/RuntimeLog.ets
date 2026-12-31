function pad2(n: number): string {
  return n < 10 ? '0' + n.toString() : n.toString();
}

export function formatLogLine(msg: string, now: Date): string {
  const hh: string = pad2(now.getHours());
  const mm: string = pad2(now.getMinutes());
  const ss: string = pad2(now.getSeconds());
  return '[' + hh + ':' + mm + ':' + ss + '] ' + msg;
}

export function appendLogLine(logs: string[], msg: string): string[] {
  return logs.concat([formatLogLine(msg, new Date())]).slice(-200);
}

export function buildLogsExportText(logs: string[], exportedAt: string, device: string): string {
  return '流璃浏览器 运行日志\n导出时间：' + exportedAt +
    '\n设备：' + device + '\n\n' +
    (logs.length > 0 ? logs.join('\n') : '暂无日志');
}
