export type PropertyCategory = {
  value: string;
  label: string;
  propertyTypes: string[];
};

export const PROPERTY_CATEGORIES: PropertyCategory[] = [
  { value: "apartment", label: "آپارتمان", propertyTypes: ["apartment"] },
  { value: "house_villa", label: "خانه و ویلا", propertyTypes: ["house", "villa"] },
  { value: "land", label: "زمین", propertyTypes: ["land"] },
  { value: "shop", label: "مغازه", propertyTypes: ["shop"] },
  { value: "office", label: "اداری", propertyTypes: ["office"] },
  { value: "industrial", label: "صنعتی", propertyTypes: ["industrial", "warehouse"] },
  { value: "garden", label: "باغ و باغچه", propertyTypes: ["other"] },
];

export const EXCHANGE_CATEGORY = {
  label: "تهاتر",
  transactionType: "exchange",
} as const;

export function propertyTypesForCategory(value: string): string[] {
  return PROPERTY_CATEGORIES.find((category) => category.value === value)?.propertyTypes ?? [];
}
