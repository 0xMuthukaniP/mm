import { cva, type VariantProps } from "class-variance-authority";
import * as React from "react";

import { cn } from "@/lib/utils";

const alertVariants = cva(
  "relative w-full rounded-lg border p-4 [&>svg~*]:pl-7 [&>svg+div]:translate-y-[-3px] [&>svg]:absolute [&>svg]:left-4 [&>svg]:top-4",
  {
    variants: {
      variant: {
        default: "bg-background text-foreground dark:border-border dark:bg-muted/20 [&>svg]:text-foreground",
        destructive:
          "border-destructive/50 text-destructive dark:border-destructive dark:text-red-300 dark:bg-red-950/50 [&>svg]:text-destructive dark:[&>svg]:text-red-300",
        success:
          "border-green-500/50 text-green-700 dark:border-green-500/50 dark:text-green-300 dark:bg-green-950/50 [&>svg]:text-green-700 dark:[&>svg]:text-green-300",
        warning:
          "border-yellow-500/50 text-yellow-700 dark:border-yellow-500/50 dark:text-yellow-300 dark:bg-yellow-950/50 [&>svg]:text-yellow-700 dark:[&>svg]:text-yellow-300",
        info:
          "border-blue-500/50 text-blue-700 dark:border-blue-500/50 dark:text-blue-300 dark:bg-blue-950/50 [&>svg]:text-blue-700 dark:[&>svg]:text-blue-300",
      },
    },
    defaultVariants: {
      variant: "default",
    },
  },
);

const Alert = React.forwardRef<
  HTMLDivElement,
  React.HTMLAttributes<HTMLDivElement> & VariantProps<typeof alertVariants>
>(({ className, variant, ...props }, ref) => (
  <div
    ref={ref}
    role="alert"
    className={cn(alertVariants({ variant }), className)}
    {...props}
  />
));
Alert.displayName = "Alert";

const AlertTitle = React.forwardRef<
  HTMLParagraphElement,
  React.HTMLAttributes<HTMLHeadingElement>
>(({ className, ...props }, ref) => (
  <h5
    ref={ref}
    className={cn("mb-1 font-medium leading-none tracking-tight", className)}
    {...props}
  />
));
AlertTitle.displayName = "AlertTitle";

const AlertDescription = React.forwardRef<
  HTMLParagraphElement,
  React.HTMLAttributes<HTMLParagraphElement>
>(({ className, ...props }, ref) => (
  <div
    ref={ref}
    className={cn("text-sm [&_p]:leading-relaxed", className)}
    {...props}
  />
));
AlertDescription.displayName = "AlertDescription";

export { Alert, AlertDescription, AlertTitle };

