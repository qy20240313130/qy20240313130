import { Record, RecordJson, RecordType } from '../model/Record';

/** 存储适配接口：Mock 打桩入口 */
export interface RecordStorage {
  load(): Promise<string | null>;

  save(json: string): Promise<void>;
}

/** 分类统计项：饼图数据源 */
export class CategoryItem {
  name: string;
  money: number;
  percent: number;

  constructor(name: string, money: number, percent: number) {
    this.name = name;
    this.money = money;
    this.percent = percent;
  }
}

/** 月度汇总结果 */
export class SummaryStats {
  income: number = 0;
  expend: number = 0;
  balance: number = 0;
  categories: CategoryItem[] = [];
}

export enum RecordFilter {
  ALL = 0,
  INCOME = 1,
  EXPEND = 2
}

/**
 * 业务核心：记录仓库，负责持久化、增删改查、筛选与月度统计
 */
export class RecordRepository {
  private static instance: RecordRepository = new RecordRepository();
  private storage: RecordStorage | null = null;
  private records: Record[] = [];
  private loaded: boolean = false;

  private constructor() {
  }

  static getInstance(): RecordRepository {
    return RecordRepository.instance;
  }

  init(storage: RecordStorage): void {
    this.storage = storage;
  }

  /** 仅供单元测试清理内存态 */
  reset(): void {
    this.records = [];
    this.loaded = false;
  }

  async loadAll(): Promise<Record[]> {
    if (this.storage === null) {
      this.records = [];
      this.loaded = true;
      return this.records;
    }
    const text = await this.storage.load();
    this.records = this.decode(text);
    this.loaded = true;
    return this.records;
  }

  /** JSON 损坏时降级为空列表，保证应用能启动 */
  private decode(text: string | null): Record[] {
    if (text === null || text === '') {
      return [];
    }
    try {
      const arr = JSON.parse(text) as RecordJson[];
      if (!Array.isArray(arr)) {
        return [];
      }
      const list: Record[] = [];
      for (let i = 0; i < arr.length; i++) {
        if (arr[i] !== null && arr[i] !== undefined) {
          list.push(Record.fromJson(arr[i]));
        }
      }
      return list;
    } catch (e) {
      return [];
    }
  }

  private async persist(): Promise<void> {
    if (this.storage === null) {
      return;
    }
    await this.storage.save(JSON.stringify(this.records.map((item: Record) => item.toJson())));
  }

  /** 新增：自动分配唯一 id，写盘失败异常上抛 */
  async add(record: Record): Promise<Record> {
    const item = record.clone();
    item.id = this.nextId();
    this.records.push(item);
    await this.persist();
    return item;
  }

  async update(record: Record): Promise<void> {
    const index = this.indexOf(record.id);
    if (index < 0) {
      return;
    }
    this.records[index] = record.clone();
    await this.persist();
  }

  async remove(id: number): Promise<void> {
    this.records = this.records.filter((item: Record) => item.id !== id);
    await this.persist();
  }

  find(id: number): Record | null {
    const index = this.indexOf(id);
    return index < 0 ? null : this.records[index];
  }

  all(): Record[] {
    return this.records;
  }

  private nextId(): number {
    let max = 0;
    for (let i = 0; i < this.records.length; i++) {
      if (this.records[i].id > max) {
        max = this.records[i].id;
      }
    }
    return max + 1;
  }

  private indexOf(id: number): number {
    for (let i = 0; i < this.records.length; i++) {
      if (this.records[i].id === id) {
        return i;
      }
    }
    return -1;
  }

  /** 按收支类型与月份筛选；月份传空串表示不限月份 */
  query(filter: RecordFilter, month: string): Record[] {
    const result: Record[] = [];
    for (let i = 0; i < this.records.length; i++) {
      const item = this.records[i];
      if (filter === RecordFilter.INCOME && !item.isIncome()) {
        continue;
      }
      if (filter === RecordFilter.EXPEND && item.isIncome()) {
        continue;
      }
      if (month !== '' && item.monthKey() !== month) {
        continue;
      }
      result.push(item);
    }
    return result;
  }

  /** 月度汇总 + 支出分类占比（按金额从大到小） */
  summary(month: string): SummaryStats {
    const stats = new SummaryStats();
    const categoryMap = new Map<string, number>();
    for (let i = 0; i < this.records.length; i++) {
      const item = this.records[i];
      if (item.monthKey() !== month) {
        continue;
      }
      if (item.isIncome()) {
        stats.income += item.money;
      } else {
        stats.expend += item.money;
        const old = categoryMap.get(item.category);
        categoryMap.set(item.category, (old === undefined ? 0 : old) + item.money);
      }
    }
    stats.income = RecordRepository.round2(stats.income);
    stats.expend = RecordRepository.round2(stats.expend);
    stats.balance = RecordRepository.round2(stats.income - stats.expend);
    const list: CategoryItem[] = [];
    categoryMap.forEach((money: number, name: string) => {
      const percent = stats.expend === 0 ? 0 : money / stats.expend;
      list.push(new CategoryItem(name, RecordRepository.round2(money), percent));
    });
    list.sort((a: CategoryItem, b: CategoryItem) => b.money - a.money);
    stats.categories = list;
    return stats;
  }

  /** 浮点累加误差修正 */
  static round2(value: number): number {
    return Math.round(value * 100) / 100;
  }
}
