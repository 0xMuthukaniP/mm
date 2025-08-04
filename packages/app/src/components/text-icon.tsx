import { LucideProps } from "lucide-react"
import { forwardRef } from "react"

interface TextIconProps extends LucideProps {
    text: string
}

const TextIcon = forwardRef<SVGSVGElement, TextIconProps>(({
    size = 24,
    text,
    ...props
}, ref) => {
    // Get color from props or default to currentColor to match Lucide behavior
    const { color = 'currentColor', ...restProps } = props

    // Get first letter and uppercase it
    const letter = text.charAt(0).toUpperCase()

    return (
        <svg
            ref={ref}
            width={size}
            height={size}
            viewBox="0 0 24 24"
            fill="none"
            stroke={color}
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
            {...restProps}
            className="rounded-md bg-black text-white shrink-0"
        >
            <text
                x="50%"
                y="50%"
                dominantBaseline="central"
                textAnchor="middle"
                fontSize="12"
                fontWeight="500"
                fontFamily="ui-sans-serif, system-ui, sans-serif"
                fill="white"
                stroke="none"
            >
                {letter}
            </text>
        </svg>
    )
})

TextIcon.displayName = 'TextIcon'

export const createTextIcon = (text: string) => {
    const WorkspaceIcon = forwardRef<SVGSVGElement, LucideProps>((props, ref) => (
        <TextIcon ref={ref} text={text} {...props} />
    ))
    WorkspaceIcon.displayName = `WorkspaceIcon(${text})`
    return WorkspaceIcon
}