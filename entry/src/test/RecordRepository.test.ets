import { describe, beforeEach, it, expect } from '@ohos/hypium';
import { Record, RecordType } from '../main/ets/model/Record';
import { RecordRepository, RecordStorage, RecordFilter } from '../main/ets/service/RecordRepository';
import { checkMoney } from '../main/ets/common/DateUtil';

/** Mock 打桩：用内存字符串替代 Preferences，测试不依赖设备存储 */
class FakeStorage implements RecordStorage {
  json: string | null = null;
  saveCount: number = 0;

  async load(): Promise<string | null> {
    return this.json;
  }

  async save(json: string): Promise<void> {
    this.json = json;
    this.saveCount++;
  }
}

function expend(category: string, money: number, date: string): Record {
  return Record.create(RecordType.EXPEND, category, money, date, '');
}

function income(category: string, money: number, date: string): Record {
  return Record.create(RecordType.INCOME, category, money, date, '');
}

export default function recordRepositoryTest() {
  describe('RecordRepositoryTest', () => {
    let repo: RecordRepository = RecordRepository.getInstance();
    let storage: FakeStorage = new FakeStorage();

    beforeEach(async () => {
      repo.reset();
      storage = new FakeStorage();
      repo.init(storage);
      await repo.loadAll();
    });

    it('T01_add_assignsIncreasingId', 0, async () => {
      await repo.add(expend('餐饮', 25, '2026-12-01'));
      await repo.add(expend('交通', 6, '2026-12-02'));
      expect(repo.all()[0].id).assertEqual(1);
      expect(repo.all()[1].id).assertEqual(2);
    });

    it('T02_add_persistsAndReloads', 0, async () => {
      await repo.add(income('工资', 3000, '2026-12-01'));
      expect(storage.json === null).assertFalse();
      repo.reset();
      repo.init(storage);
      const list = await repo.loadAll();
      expect(list.length).assertEqual(1);
      expect(list[0].money).assertEqual(3000);
      expect(list[0].type).assertEqual(RecordType.INCOME);
    });

    it('T03_update_changesFields', 0, async () => {
      const item = await repo.add(expend('餐饮', 20, '2026-12-01'));
      const edited = new Record(item.id, RecordType.EXPEND, '购物', 88.5, '2026-12-03', '买书');
      await repo.update(edited);
      const found = repo.find(item.id);
      expect(found !== null).assertTrue();
      if (found !== null) {
        expect(found.category).assertEqual('购物');
        expect(found.money).assertEqual(88.5);
        expect(found.remark).assertEqual('买书');
      }
    });

    it('T04_remove_deletesRecord', 0, async () => {
      const a = await repo.add(expend('餐饮', 20, '2026-12-01'));
      await repo.add(expend('交通', 10, '2026-12-02'));
      await repo.remove(a.id);
      expect(repo.all().length).assertEqual(1);
      expect(repo.find(a.id)).assertNull();
    });

    it('T05_query_incomeOnly', 0, async () => {
      await repo.add(income('工资', 3000, '2026-12-01'));
      await repo.add(expend('餐饮', 30, '2026-12-01'));
      const list = repo.query(RecordFilter.INCOME, '');
      expect(list.length).assertEqual(1);
      expect(list[0].isIncome()).assertTrue();
    });

    it('T06_query_expendOnly', 0, async () => {
      await repo.add(income('兼职', 200, '2026-12-01'));
      await repo.add(expend('学习', 59, '2026-12-01'));
      await repo.add(expend('餐饮', 15, '2026-12-02'));
      const list = repo.query(RecordFilter.EXPEND, '');
      expect(list.length).assertEqual(2);
    });

    it('T07_query_byMonth', 0, async () => {
      await repo.add(expend('餐饮', 20, '2026-11-20'));
      await repo.add(expend('餐饮', 30, '2026-12-01'));
      expect(repo.query(RecordFilter.ALL, '2026-11').length).assertEqual(1);
      expect(repo.query(RecordFilter.ALL, '2026-12').length).assertEqual(1);
    });

    it('T08_summary_incomeExpendBalance', 0, async () => {
      await repo.add(income('工资', 3000, '2026-12-01'));
      await repo.add(expend('餐饮', 20.1, '2026-12-02'));
      await repo.add(expend('交通', 9.9, '2026-12-03'));
      const stats = repo.summary('2026-12');
      expect(stats.income).assertEqual(3000);
      expect(stats.expend).assertEqual(30);
      expect(stats.balance).assertEqual(2970);
    });

    it('T09_summary_categoryPercentSum', 0, async () => {
      await repo.add(expend('餐饮', 50, '2026-12-02'));
      await repo.add(expend('交通', 30, '2026-12-03'));
      await repo.add(expend('学习', 20, '2026-12-04'));
      const stats = repo.summary('2026-12');
      let sum = 0;
      for (let i = 0; i < stats.categories.length; i++) {
        sum += stats.categories[i].percent;
      }
      expect(Math.abs(sum - 1) < 0.0001).assertTrue();
    });

    it('T10_summary_categorySortedByMoney', 0, async () => {
      await repo.add(expend('餐饮', 10, '2026-12-02'));
      await repo.add(expend('购物', 80, '2026-12-03'));
      await repo.add(expend('交通', 30, '2026-12-04'));
      const stats = repo.summary('2026-12');
      expect(stats.categories[0].name).assertEqual('购物');
      expect(stats.categories[2].name).assertEqual('餐饮');
    });

    it('T11_checkMoney_empty', 0, () => {
      const result = checkMoney('  ');
      expect(result.ok).assertFalse();
      expect(result.message).assertEqual('请输入金额');
    });

    it('T12_checkMoney_notNumber', 0, () => {
      const result = checkMoney('12a');
      expect(result.ok).assertFalse();
      expect(result.message).assertEqual('金额必须是数字');
    });

    it('T13_checkMoney_tooManyDecimals', 0, () => {
      const result = checkMoney('12.345');
      expect(result.ok).assertFalse();
      expect(result.message).assertEqual('金额最多保留两位小数');
    });

    it('T14_checkMoney_overLimit', 0, () => {
      const result = checkMoney('1000001');
      expect(result.ok).assertFalse();
      expect(result.message).assertEqual('单笔金额不能超过 100 万');
    });

    it('T15_checkMoney_valid', 0, () => {
      const result = checkMoney('32.5');
      expect(result.ok).assertTrue();
      expect(result.value).assertEqual(32.5);
    });

    it('T16_load_brokenJsonFallback', 0, async () => {
      storage.json = '[{"id":1,,}]';
      const list = await repo.loadAll();
      expect(list.length).assertEqual(0);
    });
  });
}
