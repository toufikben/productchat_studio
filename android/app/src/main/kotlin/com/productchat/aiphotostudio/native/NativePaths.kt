package com.productchat.aiphotostudio.native

/**
 * Builds a unique output path that never equals [input].
 *
 * A trailing extension is stripped only when its dot belongs to the file name
 * (i.e. appears after the last '/'). The previous `path.replace(Regex("\\.[^.]+$"), ...)`
 * left an extension-less path untouched, so the caller wrote its output over the
 * source image. Appending [suffix] + ".png" guarantees a distinct file.
 */
fun derivedOutputPath(input: String, suffix: String): String {
    val lastSlash = input.lastIndexOf('/')
    val lastDot = input.lastIndexOf('.')
    val base = if (lastDot > lastSlash) input.substring(0, lastDot) else input
    return "$base$suffix.png"
}
