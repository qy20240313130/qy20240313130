/** 首页 → 录入页的跳转参数：id 为 -1 表示新增，否则为修改 */
export class RecordRouteParams {
  id: number;

  constructor(id: number) {
    this.id = id;
  }
}
