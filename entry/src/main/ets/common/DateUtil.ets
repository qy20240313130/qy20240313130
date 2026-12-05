/**
 * 日期工具与金额校验：录入页、统计页、测试共用
 */
export class CheckResult {
  ok: boolean;
  value: number;
  message: string;

  constructor(ok: boolean, value: number, message: string) {
    this.ok = ok;
    this.value = value;
    this.message = message;
  }
}

function pad2(value: number): string {
  return value < 10 ? '0' + value : '' + value;
}

/** 统一格式 yyyy-MM-dd */
export function formatDate(date: Date): string {
  return date.getFullYear() + '-' + pad2(date.getMonth() + 1) + '-' + pad2(date.getDate());
}

export function todayString(): string {
  return formatDate(new Date());
}

export function monthOf(date: string): string {
  return date.length >= 7 ? date.substring(0, 7) : '';
}

/** 金额文本校验：非空、纯数字、大于 0、最多两位小数 */
export function checkMoney(text: string): CheckResult {
  const value = text.trim();
  if (value.length === 0) {
    return new CheckResult(false, 0, '请输入金额');
  }
  const num = Number(value);
  if (isNaN(num)) {
    return new CheckResult(false, 0, '金额必须是数字');
  }
  if (num <= 0) {
    return new CheckResult(false, 0, '金额必须大于 0');
  }
  const dot = value.indexOf('.');
  if (dot >= 0 && value.length - dot - 1 > 2) {
    return new CheckResult(false, 0, '金额最多保留两位小数');
  }
  if (num > 1000000) {
    return new CheckResult(false, 0, '单笔金额不能超过 100 万');
  }
  return new CheckResult(true, Math.round(num * 100) / 100, '');
}
