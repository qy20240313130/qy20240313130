import { router, promptAction } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Record, RecordType, CATEGORIES, INCOME_CATEGORIES } from '../model/Record';
import { RecordRouteParams } from '../model/RecordRouteParams';
import { RecordRepository } from '../service/RecordRepository';
import { PrefsRecordStorage } from '../service/PrefsRecordStorage';
import { checkMoney, CheckResult, formatDate, todayString } from '../common/DateUtil';

@Entry
@Component
struct AddRecord {
  @State recordId: number = -1;
  @State type: RecordType = RecordType.EXPEND;
  @State moneyText: string = '';
  @State category: string = '餐饮';
  @State date: string = todayString();
  @State remark: string = '';
  @State isEdit: boolean = false;
  private repo: RecordRepository = RecordRepository.getInstance();

  aboutToAppear(): void {
    this.repo.init(new PrefsRecordStorage(getContext(this) as common.UIAbilityContext));
    const params = router.getParams() as RecordRouteParams;
    if (params !== null && params !== undefined && params.id > 0) {
      this.loadRecord(params.id);
    }
  }

  async loadRecord(id: number): Promise<void> {
    await this.repo.loadAll();
    const item = this.repo.find(id);
    if (item === null) {
      return;
    }
    this.recordId = item.id;
    this.isEdit = true;
    this.type = item.type;
    this.moneyText = item.money.toFixed(2);
    this.category = item.category;
    this.date = item.date;
    this.remark = item.remark;
  }

  categories(): string[] {
    return this.type === RecordType.INCOME ? INCOME_CATEGORIES : CATEGORIES;
  }

  switchType(next: RecordType): void {
    if (this.type === next) {
      return;
    }
    this.type = next;
    // 切换收支类型时分类集合不同，自动落到第一个合法分类
    this.category = this.categories()[0];
  }

  pickDate(): void {
    DatePickerDialog.show({
      start: new Date(2020, 0, 1),
      end: new Date(2030, 11, 31),
      selected: new Date(this.date + 'T00:00:00'),
      onDateAccept: (value: Date) => {
        this.date = formatDate(value);
      }
    });
  }

  onSave(): void {
    const money: CheckResult = checkMoney(this.moneyText);
    if (!money.ok) {
      AlertDialog.show({
        title: '无法保存',
        message: money.message,
        confirm: { value: '知道了', action: () => {
        } }
      });
      return;
    }
    if (this.category.length === 0) {
      AlertDialog.show({
        title: '无法保存',
        message: '请选择分类',
        confirm: { value: '知道了', action: () => {
        } }
      });
      return;
    }
    if (this.isEdit) {
      const item = new Record(this.recordId, this.type, this.category, money.value, this.date, this.remark.trim());
      this.repo.update(item).then(() => {
        promptAction.showToast({ message: '修改成功', duration: 1500 });
        router.back();
      });
    } else {
      const item = Record.create(this.type, this.category, money.value, this.date, this.remark.trim());
      this.repo.add(item).then(() => {
        promptAction.showToast({ message: '记账成功', duration: 1500 });
        router.back();
      });
    }
  }

  onDelete(): void {
    AlertDialog.show({
      title: '删除记录',
      message: '删除后无法恢复，确定删除这条记录吗？',
      primaryButton: { value: '取消', action: () => {
      } },
      secondaryButton: {
        value: '删除',
        fontColor: '#E5484D',
        action: () => {
          this.repo.remove(this.recordId).then(() => {
            promptAction.showToast({ message: '已删除', duration: 1500 });
            router.back();
          });
        }
      }
    });
  }

  @Builder
  Label(text: string) {
    Text(text).fontSize(12).fontColor('#6E7B91').width('100%').margin({ top: 16, bottom: 8 })
  }

  build() {
    Column() {
      Row() {
        Text('取消').fontSize(15).fontColor('#6E7B91').onClick(() => {
          router.back();
        })
        Blank()
        Text(this.isEdit ? '编辑记录' : '记一笔').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#1F2329')
        Blank()
        Text('保存').fontSize(15).fontWeight(FontWeight.Medium).fontColor('#3B6EF3').onClick(() => {
          this.onSave();
        })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 14 })

      Scroll() {
        Column() {
          // 收支类型
          Row({ space: 10 }) {
            Text('支出')
              .layoutWeight(1)
              .textAlign(TextAlign.Center)
              .fontSize(15)
              .fontColor(this.type === RecordType.EXPEND ? Color.White : '#6E7B91')
              .backgroundColor(this.type === RecordType.EXPEND ? '#E5484D' : Color.White)
              .padding({ top: 10, bottom: 10 })
              .borderRadius(8)
              .onClick(() => {
                this.switchType(RecordType.EXPEND);
              })
            Text('收入')
              .layoutWeight(1)
              .textAlign(TextAlign.Center)
              .fontSize(15)
              .fontColor(this.type === RecordType.INCOME ? Color.White : '#6E7B91')
              .backgroundColor(this.type === RecordType.INCOME ? '#22A06B' : Color.White)
              .padding({ top: 10, bottom: 10 })
              .borderRadius(8)
              .onClick(() => {
                this.switchType(RecordType.INCOME);
              })
          }
          .width('100%')

          this.Label('金额（元）')
          TextInput({ text: this.moneyText, placeholder: '例如 32.50' })
            .type(InputType.NUMBER_DECIMAL)
            .height(48)
            .backgroundColor(Color.White)
            .borderRadius(10)
            .fontSize(20)
            .onChange((value: string) => {
              this.moneyText = value;
            })

          this.Label('分类')
          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(this.categories(), (name: string) => {
              Text(name)
                .fontSize(13)
                .fontColor(this.category === name ? Color.White : '#6E7B91')
                .backgroundColor(this.category === name ? '#3B6EF3' : Color.White)
                .padding({ left: 14, right: 14, top: 8, bottom: 8 })
                .borderRadius(16)
                .margin({ right: 8, bottom: 8 })
                .onClick(() => {
                  this.category = name;
                })
            }, (name: string) => name)
          }
          .width('100%')

          this.Label('日期')
          Row() {
            Text(this.date).fontSize(14).fontColor('#1F2329')
            Blank()
            Text('选择').fontSize(12).fontColor('#3B6EF3')
          }
          .width('100%')
          .height(44)
          .padding({ left: 12, right: 12 })
          .backgroundColor(Color.White)
          .borderRadius(10)
          .onClick(() => {
            this.pickDate();
          })

          this.Label('备注（可选）')
          TextInput({ text: this.remark, placeholder: '例如 食堂午饭' })
            .height(44)
            .backgroundColor(Color.White)
            .borderRadius(10)
            .maxLength(40)
            .onChange((value: string) => {
              this.remark = value;
            })

          if (this.isEdit) {
            Text('删除该记录')
              .fontSize(14)
              .fontColor('#E5484D')
              .width('100%')
              .textAlign(TextAlign.Center)
              .padding(14)
              .margin({ top: 28, bottom: 20 })
              .backgroundColor(Color.White)
              .borderRadius(10)
              .onClick(() => {
                this.onDelete();
              })
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
        .constraintSize({ minHeight: '100%' })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F3F4F8')
  }
}
