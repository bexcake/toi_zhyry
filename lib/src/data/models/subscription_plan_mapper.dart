import '../../domain/entities/subscription_plan.dart';
import 'mapper_utils.dart';

class SubscriptionPlanMapper {
  static SubscriptionPlan fromJson(Map<String, dynamic> json) {
    return SubscriptionPlan(
      id: readString(json['id']),
      name: readString(json['name']),
      slug: readString(json['slug']),
      description: readString(json['description']),
      price: readDouble(json['price']),
      durationDays: readInt(json['durationDays']),
      isFree: readBool(json['isFree']),
      status: readString(json['status']),
      displayOrder: readInt(json['displayOrder']),
    );
  }
}
