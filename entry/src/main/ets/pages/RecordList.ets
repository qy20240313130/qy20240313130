import { router, promptAction } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Record, RecordType } from '../model/Record';
import { RecordRouteParams } from '../model/RecordRouteParams';
import { RecordRepository, RecordFilter } from '../service/RecordRepository';
import { PrefsRecordStorage } from '../service/PrefsRecordStorage';

@Entry
@Component
struct RecordList {
  @State filter: RecordFilter = RecordFilter.ALL;
  @State month: string = '';
  @State list: Record[] = [];
  @State monthOptions: string[] = [];
  @State showMonthPicker: boolean = false;
  private repo: RecordRepository = RecordRepository.getInstance();

  aboutToAppear(): void {
    this.repo.init(new PrefsRecordStorage(getContext(this) as common.UIAbilityContext));
    this.refresh();
  }

  onPageShow(): void {
    this.refresh();
  }

  async refresh(): Promise<void> {
    await this.repo.loadAll();
    this.list = this.repo.query(this.filter, this.month);
    const months: string[] = [];
    const all: Record[] = this.repo.all();
    for (let i = 0; i < all.length; i++) {
      const key = all[i].monthKey();
      if (key !== '' && !months.includes(key)) {
        months.push(key);
      }
    }
    months.sort((a: string, b: string) => a < b ? 1 : -1);
    this.monthOptions = months;
  }

  monthLabel(): string {
    return this.month === '' ? '全部月份' : this.month;
  }

  totalText(): string {
    let income: number = 0;
    let expend: number = 0;
    for (let i = 0; i < this.list.length; i++) {
      if (this.list[i].isIncome()) {
        income += this.list[i].money;
      } else {
        expend += this.list[i].money;
      }
    }
    return '收入 ¥' + income.toFixed(2) + '　支出 ¥' + expend.toFixed(2);
  }

  removeRecord(item: Record): void {
    AlertDialog.show({
      title: '删除记录',
      message: '确定删除「' + item.category + ' ' + item.amountText() + '」这条记录吗？删除后无法恢复。',
      primaryButton: { value: '取消', action: () => {
      } },
      secondaryButton: {
        value: '删除',
        fontColor: '#E5484D',
        action: () => {
          this.repo.remove(item.id).then(() => {
            promptAction.showToast({ message: '已删除', duration: 1500 });
            this.refresh();
          });
        }
      }
    });
  }

  @Builder
  FilterChip(label: string, value: RecordFilter) {
    Text(label)
      .fontSize(13)
      .fontColor(this.filter === value ? Color.White : '#6E7B91')
      .backgroundColor(this.filter === value ? '#3B6EF3' : Color.White)
      .padding({ left: 14, right: 14, top: 7, bottom: 7 })
      .borderRadius(16)
      .margin({ right: 8 })
      .onClick(() => {
        this.filter = value;
        this.refresh();
      })
  }

  build() {
    Column() {
      Row() {
        Text('返回').fontSize(15).fontColor('#6E7B91').onClick(() => {
          router.back();
        })
        Blank()
        Text('全部记录').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#1F2329')
        Blank()
        Text('新增').fontSize(15).fontColor('#3B6EF3').onClick(() => {
          router.pushUrl({ url: 'pages/AddRecord', params: new RecordRouteParams(-1) });
        })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 14 })

      Row({ space: 0 }) {
        this.FilterChip('全部', RecordFilter.ALL)
        this.FilterChip('收入', RecordFilter.INCOME)
        this.FilterChip('支出', RecordFilter.EXPEND)
        Blank()
        Text(this.monthLabel())
          .fontSize(12)
          .fontColor('#3B6EF3')
          .backgroundColor('#EEF3FF')
          .padding({ left: 10, right: 10, top: 6, bottom: 6 })
          .borderRadius(14)
          .onClick(() => {
            this.showMonthPicker = !this.showMonthPicker;
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16 })

      if (this.showMonthPicker) {
        Column() {
          Text('全部月份')
            .fontSize(13)
            .fontColor(this.month === '' ? '#3B6EF3' : '#41464F')
            .width('100%')
            .padding(8)
            .onClick(() => {
              this.month = '';
              this.showMonthPicker = false;
              this.refresh();
            })
          ForEach(this.monthOptions, (key: string) => {
            Text(key)
              .fontSize(13)
              .fontColor(this.month === key ? '#3B6EF3' : '#41464F')
              .width('100%')
              .padding(8)
              .onClick(() => {
                this.month = key;
                this.showMonthPicker = false;
                this.refresh();
              })
          }, (key: string) => key)
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
        .backgroundColor(Color.White)
        .borderRadius(10)
        .margin({ left: 16, right: 16, top: 10 })
      }

      Text(this.totalText())
        .fontSize(12)
        .fontColor('#6E7B91')
        .width('100%')
        .padding({ left: 16, top: 12, bottom: 4 })

      if (this.list.length === 0) {
        Column() {
          Text('还没有记录').fontSize(16).fontColor('#41464F')
          Text('点右上角「新增」记下第一笔收支').fontSize(12).fontColor('#9AA0A6').margin({ top: 8 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List({ space: 8 }) {
          ForEach(this.list, (item: Record) => {
            ListItem() {
              Row() {
                Row() {
                  Column({ space: 4 }) {
                    Row({ space: 6 }) {
                      Text(item.category).fontSize(14).fontWeight(FontWeight.Medium).fontColor('#1F2329')
                      Text(item.isIncome() ? '收入' : '支出')
                        .fontSize(10)
                        .fontColor(item.isIncome() ? '#22A06B' : '#E5484D')
                        .backgroundColor(item.isIncome() ? '#EBF7F1' : '#FDEEEE')
                        .padding({ left: 5, right: 5, top: 2, bottom: 2 })
                        .borderRadius(4)
                    }

                    Text(item.date + (item.remark !== '' ? '　' + item.remark : ''))
                      .fontSize(11)
                      .fontColor('#9AA0A6')
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)

                  Text(item.amountText())
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(item.isIncome() ? '#22A06B' : '#E5484D')
                    .margin({ right: 10 })
                }
                .layoutWeight(1)
                .onClick(() => {
                  router.pushUrl({ url: 'pages/AddRecord', params: new RecordRouteParams(item.id) });
                })

                Text('删除')
                  .fontSize(11)
                  .fontColor('#9AA0A6')
                  .padding({ left: 4, top: 8, bottom: 8 })
                  .onClick(() => {
                    this.removeRecord(item);
                  })
              }
              .width('100%')
              .padding(14)
              .backgroundColor(Color.White)
              .borderRadius(10)
            }
          }, (item: Record) => item.id + '_' + item.money + '_' + item.category + '_' + item.type + '_' + item.date + '_' + item.remark)
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 16, right: 16 })
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F3F4F8')
  }
}
