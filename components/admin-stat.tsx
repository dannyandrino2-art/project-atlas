import { Card } from '@/components/ui/card';
export function AdminStat({label,value,change}:{label:string;value:string;change:string}){return <Card className="p-4"><p className="text-sm text-slate-500">{label}</p><p className="mt-1 text-2xl font-black">{value}</p><p className="mt-2 text-xs font-bold text-emerald-600">↑ {change}</p></Card>}
