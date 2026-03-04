import { ConnectionDetails,
  ConnectionStatus,
  ConnectionType, NetworkConnectionService } from './NetworkConnectionService';

@Entry
@Component
struct Index {
  private networkService: NetworkConnectionService = NetworkConnectionService.getInstance();
  private isInitialized: boolean = false;
  @State connectionType: ConnectionType = ConnectionType.UNKNOWN;
  @State connectionStatus: ConnectionStatus = ConnectionStatus.CHECKING;
  @State connectionMessage: string = 'Checking';
  private isNetworkAccessible: boolean = false;
  private hasWifi: boolean = false;
  private hasCellular: boolean = false;

  async aboutToAppear() {
    try {
      await this.networkService.initialize();
      this.isInitialized = true;
      this.networkService.addConnectionStatusListener((details: ConnectionDetails) => {
        this.updateConnectionStatus(details);
      });
      await this.checkConnection();
    } catch (error) {
      console.error('[Index] Init error:', JSON.stringify(error));
      this.connectionMessage = 'Service cannot be started';
    }
  }
  aboutToDisappear() {
    this.networkService.destroy();
  }

  async checkConnection() {
    const details = await this.networkService.checkConnectionStatus();
    this.updateConnectionStatus(details);
  }

  updateConnectionStatus(details: ConnectionDetails) {
    this.connectionStatus = details.status;
    this.connectionMessage = details.message;
    this.isNetworkAccessible = details.isNetworkAccessible;
    this.hasWifi = details.hasWifi;
    this.hasCellular = details.hasCellular;
    this.connectionType = details.connectionType;
  }

  async makeNetworkRequest() {
    const canRequest = await this.networkService.canMakeNetworkRequest();
    if (canRequest) {
      console.info('[Index] Request started');
    } else {
      console.error('[Index] Cannot request:', this.connectionMessage);
    }
  }
  build() {
    Column() {
      if (this.connectionStatus === ConnectionStatus.CHECKING) {
        LoadingProgress()
          .width(40)
          .height(40)
          .color(Color.White)
        Text('Checking Status...')
          .fontSize(11)
          .fontWeight(FontWeight.Normal)
          .fontColor(Color.Gray)
          .margin({ top: 8 })
      } else {
        Text(this.connectionStatus)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.connectionStatus === ConnectionStatus.CONNECTED ? Color.Green : Color.Red)
          .margin({ bottom: 4 })

        if (this.connectionStatus === ConnectionStatus.CONNECTED) {
          Text(`via ${this.connectionType}`)
            .fontSize(12)
            .fontColor(Color.White)
            .margin({ bottom: 4 })
        }

        Text(this.connectionMessage)
          .fontSize(10)
          .fontColor(Color.Gray)
          .textAlign(TextAlign.Center)
          .padding({ left: 16, right: 16 })
        Text('Tap to refresh')
          .fontSize(10)
          .fontColor(Color.Gray)
          .margin({ top: 12 })
          .opacity(0.6)
      }
    }
    .height('100%')
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.connectionStatus = ConnectionStatus.CHECKING;
      setTimeout(() => {
        this.checkConnection();
      }, 500); // Small delay to let user see loading UI
    })
  }
}