export type SupplierCode = 'brazil' | 'europe';

export interface SupplierProduct {
  id: string;
  name: string;
  description: string;
  price: number;
  image: string;
  createdAt?: string;
  updatedAt?: string;
  hasDiscount?: boolean;
  discountValue?: number;
  department?: string;
  departamento?: string;
}

export interface SupplierProductWithSource extends SupplierProduct {
  supplier: SupplierCode;
}
