import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { RecordStorage } from './RecordRepository';

const STORE_NAME: string = 'account_book_store';
const KEY_RECORDS: string = 'records_json';

/**
 * Preferences 实现：整表 JSON 落盘，put 之后必须 flush
 */
export class PrefsRecordStorage implements RecordStorage {
  private context: common.UIAbilityContext;
  private store: preferences.Preferences | null = null;

  constructor(context: common.UIAbilityContext) {
    this.context = context;
  }

  private async getStore(): Promise<preferences.Preferences> {
    if (this.store !== null) {
      return this.store;
    }
    this.store = await preferences.getPreferences(this.context, STORE_NAME);
    return this.store;
  }

  async load(): Promise<string | null> {
    const store = await this.getStore();
    const value = await store.get(KEY_RECORDS, '') as string;
    return value === '' ? null : value;
  }

  async save(json: string): Promise<void> {
    const store = await this.getStore();
    await store.put(KEY_RECORDS, json);
    await store.flush();
  }
}
