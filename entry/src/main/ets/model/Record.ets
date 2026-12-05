/**
 * 收支记录数据模型
 * 对应报告 3.2 表3.1
 */

/** 收支类型：用字符串枚举，序列化后仍是 income / expend */
export enum RecordType {
  INCOME = 'income',
  EXPEND = 'expend'
}

/** 磁盘存储结构（与 Record 字段一一对应） */
export interface RecordJson {
  id: number;
  type: string;
  category: string;
  money: number;
  date: string;
  remark: string;
}

/** 分类常量：录入页与统计页共用同一套口径 */
export const CATEGORIES: string[] = ['餐饮', '交通', '学习', '购物', '工资', '兼职'];
export const INCOME_CATEGORIES: string[] = ['工资', '兼职'];

export class Record {
  id: number;
  type: RecordType;
  category: string;
  /** 金额单位：元，保留两位小数 */
  money: number;
  /** 日期字符串，格式 yyyy-MM-dd */
  date: string;
  remark: string;

  constructor(id: number, type: RecordType, category: string, money: number, date: string, remark: string) {
    this.id = id;
    this.type = type;
    this.category = category;
    this.money = money;
    this.date = date;
    this.remark = remark;
  }

  /** 新增时 id 传 0，由仓库按当前最大 id + 1 分配 */
  static create(type: RecordType, category: string, money: number, date: string, remark: string): Record {
    return new Record(0, type, category, money, date, remark);
  }

  static fromJson(json: RecordJson): Record {
    return new Record(
      json.id ?? 0,
      json.type === 'income' ? RecordType.INCOME : RecordType.EXPEND,
      json.category ?? '餐饮',
      json.money ?? 0,
      json.date ?? '',
      json.remark ?? ''
    );
  }

  toJson(): RecordJson {
    return {
      id: this.id,
      type: this.type as string,
      category: this.category,
      money: this.money,
      date: this.date,
      remark: this.remark
    } as RecordJson;
  }

  clone(): Record {
    return new Record(this.id, this.type, this.category, this.money, this.date, this.remark);
  }

  isIncome(): boolean {
    return this.type === RecordType.INCOME;
  }

  /** 金额展示：收入带 +，支出带 - */
  amountText(): string {
    const sign = this.isIncome() ? '+' : '-';
    return sign + '¥' + this.money.toFixed(2);
  }

  /** 取日期所在月份，格式 yyyy-MM，用于月份筛选 */
  monthKey(): string {
    return this.date.length >= 7 ? this.date.substring(0, 7) : '';
  }
}
