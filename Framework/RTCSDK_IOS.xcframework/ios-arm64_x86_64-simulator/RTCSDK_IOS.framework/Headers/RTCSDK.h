#ifndef __RTCSDK_H__
#define __RTCSDK_H__
#import <Foundation/Foundation.h>
#import <CoreGraphics/CGGeometry.h>
#include <RTCSDK_IOS/RTCQueue.h>
#include <RTCSDK_IOS/RTCSDK_Def.h>

NS_ASSUME_NONNULL_BEGIN

/* 初始化信息*/
CRVSDK_EXPORT
@interface SdkInitDat : NSObject

@property (nonatomic, copy) NSString *sdkDatSavePath; // sdk内部使用的文件位置
@property (nonatomic, assign) BOOL showSDKLogConsole; // 显示日志到控制台
@property (nonatomic, assign) int timeOut; // 超时时间设置(单位:ms)
@property (nonatomic, strong) NSMutableDictionary<NSString*,NSString*>* params;

@end

/* SSL证书验证配置*/
CRVSDK_EXPORT
@interface SSLVerifyCfg : NSObject
@property (nonatomic, assign) BOOL     bVerifySSLCert;    //是否校验服务器SSL证书，默认校验
@property (nonatomic, copy) NSString*  clientTrustedCaList;        //私有根CA证书，PEM格式，用于校验服务器的自签SSL证书（CA机构颁发的证书传空，内部使用系统证书验证机制）
@end


CRVSDK_EXPORT
@interface RTCSDK : NSObject

/**
 单例方法
 @return 单例对象
 */
+ (RTCSDK *)shareInstance;

/**
 获取SDK版本号
 @return SDK版本号
 */
+ (NSString *)getRTCSDKVer;

/**
 初始化SDK
 @param dat 初始化参数
 @return 初始化结果
 */
- (CRVIDEOSDK_ERR_DEF)initSDK:(SdkInitDat *)dat;

- (void)setSDKParams:(NSMutableDictionary<NSString*,NSString*>*)params;
/**
 初始化是否成功
 @return 初始化是否成功
 */
- (BOOL)isInitSuccess;

/**
 反初始化(即使init失败)
 */
- (void)uninit;

/**
 硬解配置
 
 jsonParams参数说明：

 | 参数 | 类型 | 说明 |
 | :- | :- | :- |
 | StreamType | string | 哪些流开启硬解，取值：</br>"all":所有</br>"video":视频</br>"screen":屏幕共享</br>"media":影音共享</br>多值时格式为："video,screen" |
 | Provider | string | 硬解设备类型，取值：</br>"auto": 由SDK自动检测 |
 | FailedToSoftCodec | int | 硬解不可用时，是否自动切软解，取值：0/1 |
*/
- (BOOL)setHardwareDecode:(NSString *)jsonParams;

/**
 设置是否输出日志到日志文件
 @param isOpen 是否输出日志到日志文件
 */
- (void)setLogOpen:(BOOL)isOpen;


/**
 开始上传日志
 @param reporter 上传者
 @param server 服务器地址
 */
- (void)startLogReport:(NSString *)reporter server:(NSString *)server;

/**
 写日志
 @param level 日志等级
        - SDK_LOG_LEVEL_TRACE: 调试等级
        - SDK_LOG_LEVEL_INFO:  信息等级
        - SDK_LOG_LEVEL_WARN:  警告等级
        - SDK_LOG_LEVEL_ERR:   错误等级
 @param message 日志内容
 */
- (void)writeLog:(SDK_LOG_LEVEL)level message:(NSString *)message;

/**
 停止上传日志
 */
- (void)stopLogReport;

/**
 服务器配置
 //serverList格式：https://ip1:port1;http://ip2:port2;ip3:port3, ip3将为缺省的https
 @param serverList 服务器列表
 */
- (void)setServerAddr:(NSString *)serverList;

/**
 获取服务器地址
 @return 服务器地址
 */
- (NSString *)serverAddr;

/**
 设置SSL证书验证配置
 @param cfg SSL证书验证配置
 */
- (void)setSSLVerifyCfg:(SSLVerifyCfg *)cfg;

/**
 获取SSL证书验证配置
 @return SSL证书验证配置
 */
- (SSLVerifyCfg *)getSSLVerifyCfg;

/**
 * 设置数据加密类型
 * @param type 加密类型
 */
- (void)setDataEncryptType:(CRVIDEOSDK_DATECRYPT_TYPE)type;

/**
 * 获取当前数据加密类型
 * @return 当前加密类型
 */
- (CRVIDEOSDK_DATECRYPT_TYPE)getDataEncryptType;

/**
 * 设置推送类型、数据
 * @param type 推送类型
 * @param pushParams 推送数据
 */
-(void)setPushParams:(CRVIDEOSDK_PUSHNTF_TYPE)type pushParams:(NSString *)pushParams;

@end

NS_ASSUME_NONNULL_END

#endif  // __RTCSDK_H__

